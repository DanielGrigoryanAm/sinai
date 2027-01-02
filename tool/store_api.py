#!/usr/bin/env python3
"""Google Play and App Store Connect for tool/release.sh. Guide: docs/RELEASE.md

Only the standard library and the system's openssl. Keys are read from
~/.skap-release (or $SKAP_RELEASE_KEYS), never from the repository, and are
never printed.
"""
import base64
import glob
import json
import os
import re
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

PACKAGE = 'app.sinaisar.chat'
KEYS = os.environ.get('SKAP_RELEASE_KEYS') or os.path.expanduser('~/.skap-release')
NOTES = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..',
                     'docs', 'store', 'release_notes.json')
PLAY = 'https://androidpublisher.googleapis.com'
ASC = 'https://api.appstoreconnect.apple.com'


class Fail(Exception):
    pass


# --- HTTP and tokens ------------------------------------------------------

def http(method, url, token=None, body=None, data=None, headers=None, timeout=60):
    headers = dict(headers or {})
    if token:
        headers['Authorization'] = 'Bearer ' + token
    if body is not None:
        data = json.dumps(body).encode()
        headers['Content-Type'] = 'application/json'
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            raw = r.read()
    except urllib.error.HTTPError as e:
        text = e.read().decode(errors='replace')
        try:
            d = json.loads(text)
            if 'errors' in d:
                text = '; '.join(x.get('detail') or x.get('title', '') for x in d['errors'])
            elif isinstance(d.get('error'), dict):
                text = d['error'].get('message', text)
        except ValueError:
            pass
        raise Fail('%s %s: HTTP %s: %s' % (method, url.split('?')[0], e.code, text[:800]))
    except OSError as e:
        raise Fail('%s %s: %s' % (method, url.split('?')[0], e))
    return json.loads(raw) if raw else {}


def b64(raw):
    return base64.urlsafe_b64encode(raw).rstrip(b'=').decode()


def sign(pem, message):
    """SHA-256 signature by openssl; the key goes through a pipe, not a file."""
    r, w = os.pipe()
    os.write(w, pem)
    os.close(w)
    try:
        p = subprocess.run(['/usr/bin/openssl', 'dgst', '-sha256', '-sign', '/dev/fd/%d' % r],
                           input=message, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                           pass_fds=(r,))
    finally:
        os.close(r)
    if p.returncode:
        raise Fail('openssl could not sign with this key: is the file complete?')
    return p.stdout


def der_to_raw(der):
    """ECDSA DER (SEQUENCE of two INTEGERs) -> the 64 bytes JWT wants."""
    pos = 2
    out = b''
    for _ in range(2):
        size = der[pos + 1]
        out += der[pos + 2:pos + 2 + size].lstrip(b'\0').rjust(32, b'\0')
        pos += 2 + size
    return out


def jwt(header, claims, pem):
    msg = b64(json.dumps(header).encode()) + '.' + b64(json.dumps(claims).encode())
    sig = sign(pem, msg.encode())
    return msg + '.' + b64(der_to_raw(sig) if header['alg'] == 'ES256' else sig)


def read_key(path, what):
    if not os.path.isfile(path):
        raise Fail('%s is missing: %s (see docs/RELEASE.md)' % (what, path))
    if os.stat(path).st_mode & 0o077:
        raise Fail('other users can read %s: run chmod 600 on it' % path)
    with open(path, 'rb') as f:
        return f.read()


# --- Release notes --------------------------------------------------------

def load_notes(full):
    try:
        with open(NOTES, encoding='utf-8') as f:
            notes = json.load(f)
    except (OSError, ValueError) as e:
        raise Fail('docs/store/release_notes.json: %s' % e)
    if notes.get('version') != full:
        raise Fail('docs/store/release_notes.json is for %s, this is %s: write new notes'
                   % (notes.get('version'), full))
    texts = {k: v.strip() for k, v in notes.items() if k != 'version'}
    if not texts.get('en'):
        raise Fail('docs/store/release_notes.json has no "en" text')
    for lang, text in texts.items():
        if len(text) > 500:
            raise Fail('notes "%s": %d characters, Google Play takes 500' % (lang, len(text)))
    return texts


def note_for(texts, locale):
    return texts.get(locale.split('-')[0]) or texts['en']


# --- Google Play ----------------------------------------------------------

class Play:
    def __init__(self):
        try:
            key = json.loads(read_key(os.path.join(KEYS, 'play.json'), 'Google Play key'))
            email, pem = key['client_email'], key['private_key'].encode()
        except (ValueError, KeyError):
            raise Fail('play.json is not a service account key')
        now = int(time.time())
        token_url = 'https://oauth2.googleapis.com/token'
        assertion = jwt({'alg': 'RS256', 'typ': 'JWT'}, {
            'iss': email, 'aud': token_url, 'iat': now, 'exp': now + 3600,
            'scope': 'https://www.googleapis.com/auth/androidpublisher'}, pem)
        self.token = http('POST', token_url, data=urllib.parse.urlencode({
            'grant_type': 'urn:ietf:params:oauth:grant-type:jwt-bearer',
            'assertion': assertion}).encode())['access_token']
        self.base = '/androidpublisher/v3/applications/%s/edits' % PACKAGE
        self.edit = self.call('POST', '', {})['id']

    def call(self, method, path, body=None):
        return http(method, PLAY + self.base + path, self.token, body)

    def in_edit(self, method, path, body=None):
        return self.call(method, '/%s%s' % (self.edit, path), body)

    def close(self):
        """Drops the draft edit; nothing in it reaches Play."""
        try:
            self.in_edit('DELETE', '')
        except Fail:
            pass

    def tracks(self):
        return self.in_edit('GET', '/tracks').get('tracks', [])

    def internal_track(self):
        """Google's guide calls internal testing "qa"; "internal" is also in use."""
        names = [t['track'] for t in self.tracks()]
        return 'internal' if 'internal' in names else 'qa'

    def highest_code(self):
        codes = [b['versionCode'] for b in self.in_edit('GET', '/bundles').get('bundles', [])]
        codes += [int(c) for t in self.tracks() for r in t.get('releases', [])
                  for c in r.get('versionCodes', [])]
        return max(codes or [0])

    def release(self, track, full, texts):
        listed = [x['language'] for x in self.in_edit('GET', '/listings').get('listings', [])]
        self.in_edit('PUT', '/tracks/' + track, {'track': track, 'releases': [{
            'name': full, 'versionCodes': [full.split('+')[1]], 'status': 'completed',
            'releaseNotes': [{'language': x, 'text': note_for(texts, x)} for x in listed]}]})
        self.in_edit('POST', ':commit')

    def upload(self, aab):
        with open(aab, 'rb') as f:
            return http('POST', '%s/upload%s/%s/bundles?uploadType=media' % (PLAY, self.base, self.edit),
                        self.token, data=f, timeout=1800, headers={
                            'Content-Type': 'application/octet-stream',
                            'Content-Length': str(os.path.getsize(aab))})['versionCode']


def play_preflight(full):
    load_notes(full)
    play = Play()
    try:
        high = play.highest_code()
    finally:
        play.close()
    if int(full.split('+')[1]) <= high:
        raise Fail('Google Play already has build %d: run tool/release.sh bump' % high)
    print('Google Play: key works, latest build there is %d' % high)


def play_upload(aab, full):
    texts = load_notes(full)
    play = Play()
    try:
        code = play.upload(aab)
        if str(code) != full.split('+')[1]:
            raise Fail('Play read versionCode %s from the AAB, expected %s' % (code, full))
        play.release(play.internal_track(), full, texts)
    except BaseException:
        play.close()
        raise
    print('Android: %s is in Google Play internal testing' % full)


def play_check_submit(play, full):
    code = full.split('+')[1]
    tracks = {t['track']: [c for r in t.get('releases', []) for c in r.get('versionCodes', [])]
              for t in play.tracks()}
    if code in tracks.get('production', []):
        raise Fail('build %s is already in Play production' % code)
    if code not in tracks.get(play.internal_track(), []):
        raise Fail('build %s is not in Play internal testing: upload it first' % code)


# --- App Store Connect ----------------------------------------------------

EDITABLE = {'PREPARE_FOR_SUBMISSION', 'DEVELOPER_REJECTED', 'REJECTED',
            'METADATA_REJECTED', 'INVALID_BINARY'}
DONE = {'READY_FOR_SALE', 'READY_FOR_DISTRIBUTION', 'REPLACED_WITH_NEW_VERSION',
        'REMOVED_FROM_SALE', 'DEVELOPER_REMOVED_FROM_SALE'}


class AppStore:
    def __init__(self):
        found = glob.glob(os.path.join(KEYS, 'AuthKey_*.p8'))
        if len(found) != 1:
            raise Fail('need exactly one AuthKey_<KEY ID>.p8 in %s, found %d (see docs/RELEASE.md)'
                       % (KEYS, len(found)))
        self.pem = read_key(found[0], 'App Store Connect key')
        self.kid = re.search(r'AuthKey_(.+)\.p8$', found[0]).group(1)
        self.issuer = read_key(os.path.join(KEYS, 'issuer_id.txt'), 'Issuer ID').decode().strip()
        apps = self.get('/v1/apps', **{'filter[bundleId]': PACKAGE})
        apps = [a for a in apps if a['attributes']['bundleId'] == PACKAGE]
        if not apps:
            raise Fail('this App Store Connect key does not see ' + PACKAGE)
        self.app = apps[0]['id']

    def call(self, method, path, body=None):
        now = int(time.time())
        token = jwt({'alg': 'ES256', 'kid': self.kid, 'typ': 'JWT'}, {
            'iss': self.issuer, 'iat': now, 'exp': now + 900,
            'aud': 'appstoreconnect-v1'}, self.pem)
        return http(method, ASC + path, token, body)

    def get(self, path, **query):
        return self.call('GET', path + ('?' + urllib.parse.urlencode(query) if query else ''))['data']

    def write(self, method, kind, attributes=None, relations=None, id=None):
        data = {'type': kind}
        if id:
            data['id'] = id
        if attributes:
            data['attributes'] = attributes
        if relations:
            data['relationships'] = {k: {'data': {'type': t, 'id': i}}
                                     for k, (t, i) in relations.items()}
        return self.call(method, '/v1/' + kind + ('/' + id if id else ''), {'data': data}).get('data')

    def versions(self):
        return self.get('/v1/apps/%s/appStoreVersions' % self.app, **{'filter[platform]': 'IOS', 'limit': 50})

    def build(self, full):
        name, number = full.split('+')
        found = self.get('/v1/builds', **{
            'filter[app]': self.app, 'filter[version]': number,
            'filter[preReleaseVersion.version]': name,
            'filter[preReleaseVersion.platform]': 'IOS'})
        return found[0] if found else None


def state(version):
    a = version['attributes']
    return a.get('appStoreState') or a.get('appVersionState')


def ios_check_submit(store, full):
    """Returns (build, version to edit or None, whether the app was released)."""
    name = full.split('+')[0]
    build = store.build(full)
    if not build:
        raise Fail('App Store Connect does not have build %s (or has not shown it yet)' % full)
    processing = build['attributes']['processingState']
    if processing != 'VALID':
        raise Fail('Apple has build %s as %s: try again when it is VALID' % (full, processing))
    versions = store.versions()
    released = [v for v in versions if state(v) in DONE]
    if any(v['attributes']['versionString'] == name for v in released):
        raise Fail('version %s was already released on the App Store: bump to a new X.Y.Z' % name)
    busy = [v for v in versions if state(v) not in DONE | EDITABLE]
    if busy:
        raise Fail('version %s is %s: wait for it or cancel it in App Store Connect'
                   % (busy[0]['attributes']['versionString'], state(busy[0])))
    editable = [v for v in versions if state(v) in EDITABLE]
    return build, (editable[0] if editable else None), bool(released)


def ios_submit(store, full, texts, checked):
    build, version, released = checked
    name = full.split('+')[0]
    if version is None:
        version = store.write('POST', 'appStoreVersions', {
            'platform': 'IOS', 'versionString': name, 'releaseType': 'AFTER_APPROVAL'},
            {'app': ('apps', store.app)})
    elif version['attributes']['versionString'] != name:
        store.write('PATCH', 'appStoreVersions', {'versionString': name}, id=version['id'])
    vid = version['id']
    store.call('PATCH', '/v1/appStoreVersions/%s/relationships/build' % vid,
               {'data': {'type': 'builds', 'id': build['id']}})
    if released:  # the very first version has no "What's New"
        for loc in store.get('/v1/appStoreVersions/%s/appStoreVersionLocalizations' % vid, limit=50):
            store.write('PATCH', 'appStoreVersionLocalizations',
                        {'whatsNew': note_for(texts, loc['attributes']['locale'])}, id=loc['id'])
    drafts = store.get('/v1/reviewSubmissions', **{
        'filter[app]': store.app, 'filter[platform]': 'IOS', 'filter[state]': 'READY_FOR_REVIEW'})
    sub = drafts[0] if drafts else store.write(
        'POST', 'reviewSubmissions', {'platform': 'IOS'}, {'app': ('apps', store.app)})
    if not drafts or not store.get('/v1/reviewSubmissions/%s/items' % sub['id']):
        store.write('POST', 'reviewSubmissionItems', None, {
            'reviewSubmission': ('reviewSubmissions', sub['id']),
            'appStoreVersion': ('appStoreVersions', vid)})
    store.write('PATCH', 'reviewSubmissions', {'submitted': True}, id=sub['id'])
    print('iOS: %s was sent to App Store review' % full)


# --- Commands -------------------------------------------------------------

def submit(target, full):
    texts = load_notes(full)
    play = store = checked = None
    try:
        # Both stores are checked before either is changed.
        if target in ('all', 'ios'):
            store = AppStore()
            checked = ios_check_submit(store, full)
        if target in ('all', 'android'):
            play = Play()
            play_check_submit(play, full)
        if store:
            ios_submit(store, full, texts, checked)
        if play:
            play.release('production', full, texts)
            play = None
            print('Android: %s was sent to Google Play production' % full)
    finally:
        if play:
            play.close()


def status(full):
    print('This code: %s' % full)
    ok = True
    try:
        play = Play()
        try:
            for t in play.tracks():
                for r in t.get('releases', []):
                    print('Google Play %-12s %s (%s) %s' % (
                        t['track'], r.get('name', ''), ', '.join(r.get('versionCodes', [])), r['status']))
        finally:
            play.close()
    except Fail as e:
        ok = False
        print('Google Play: %s' % e)
    try:
        store = AppStore()
        for v in store.versions()[:4]:
            print('App Store %s %s' % (v['attributes']['versionString'], state(v)))
        build = store.build(full)
        print('TestFlight %s: %s' % (full, build['attributes']['processingState'] if build else 'not there'))
    except Fail as e:
        ok = False
        print('App Store: %s' % e)
    return 0 if ok else 1


def main(args):
    commands = {'play-preflight': (play_preflight, 1), 'play-upload': (play_upload, 2),
                'submit': (submit, 2), 'status': (status, 1)}
    if not args or args[0] not in commands or len(args) - 1 != commands[args[0]][1]:
        raise Fail('run it through tool/release.sh')
    return commands[args[0]][0](*args[1:]) or 0


if __name__ == '__main__':
    try:
        sys.exit(main(sys.argv[1:]))
    except Fail as e:
        print('ERROR: %s' % e, file=sys.stderr)
        sys.exit(1)
