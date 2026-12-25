#!/usr/bin/env python3
"""Prints the installed desktop applications as JSON for the Polariz Launchpad.
Reads only .desktop files from the standard XDG folders. Uses nothing but the standard library."""
import os, sys, json, shutil, locale

def dirs():
    home = os.environ.get('XDG_DATA_HOME') or os.path.expanduser('~/.local/share')
    sysd = (os.environ.get('XDG_DATA_DIRS') or '/usr/local/share:/usr/share').split(':')
    out = [os.path.join(home, 'applications')] + [os.path.join(d, 'applications') for d in sysd if d]
    for extra in ('~/.local/share/flatpak/exports/share/applications', '/var/lib/flatpak/exports/share/applications'):
        e = os.path.expanduser(extra)
        if e not in out:
            out.append(e)
    return out

def langs():
    code = (os.environ.get('LC_MESSAGES') or os.environ.get('LANG') or 'en').split('.')[0]
    res = []
    if code:
        res.append(code)
        if '_' in code:
            res.append(code.split('_')[0])
    return res

def parse(path):
    d, inside = {}, False
    try:
        with open(path, encoding='utf-8', errors='replace') as f:
            for line in f:
                line = line.strip()
                if not line or line.startswith('#'):
                    continue
                if line.startswith('['):
                    inside = (line == '[Desktop Entry]')
                    continue
                if inside and '=' in line:
                    k, v = line.split('=', 1)
                    d.setdefault(k.strip(), v.strip())
    except OSError:
        return None
    return d

def main():
    L = langs()
    seen, apps = set(), []
    for base in dirs():
        if not os.path.isdir(base):
            continue
        for root, _, files in os.walk(base):
            for fn in files:
                if not fn.endswith('.desktop'):
                    continue
                full = os.path.join(root, fn)
                did = os.path.relpath(full, base).replace('/', '-')
                if did in seen:
                    continue
                seen.add(did)
                e = parse(full)
                if not e or e.get('Type') != 'Application':
                    continue
                if e.get('NoDisplay', '').lower() == 'true' or e.get('Hidden', '').lower() == 'true':
                    continue
                only = [x for x in e.get('OnlyShowIn', '').split(';') if x]
                nots = [x for x in e.get('NotShowIn', '').split(';') if x]
                if (only and 'KDE' not in only) or 'KDE' in nots:
                    continue
                tryexec = e.get('TryExec')
                if tryexec and not shutil.which(tryexec):
                    continue
                name = e.get('Name', fn[:-8])
                for l in L:
                    if 'Name[%s]' % l in e:
                        name = e['Name[%s]' % l]
                        break
                apps.append({'name': name, 'icon': e.get('Icon', 'application-x-executable'), 'path': full, 'id': did})
    apps.sort(key=lambda a: a['name'].casefold())
    sys.stdout.write(json.dumps(apps))

main()
