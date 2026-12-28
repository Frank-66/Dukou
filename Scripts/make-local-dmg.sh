#!/usr/bin/env bash
# Package the verified local fork without controlling Finder.
set -euo pipefail
cd "$(dirname "$0")/.."
app="dist/release/渡口本地版.app"
version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")"
out="Dukou-Local-$version-local.1-universal.dmg"
codesign --verify --deep --strict --all-architectures "$app"
for bin in "$app/Contents/MacOS/Dukou" "$app/Contents/Helpers/DukouShareTargetsHost" "$app"/Contents/{PlugIns,Helpers}/*.appex/Contents/MacOS/*; do
    archs=" $(lipo -archs "$bin") "
    [[ "$archs" == *" arm64 "* && "$archs" == *" x86_64 "* ]]
done
tmp="$(mktemp -d "$PWD/.build/installer.XXXXXXXX")"
mount=""
cleanup() {
    if [[ -n "$mount" ]]; then hdiutil detach "$mount" -quiet || return; fi
    rm -rf "$tmp"
}
trap cleanup EXIT
stage="$tmp/root"
mkdir -p "$stage/.background"
ditto --noextattr --noqtn --norsrc "$app" "$stage/渡口本地版.app"
ln -s /Applications "$stage/Applications"
cp -X Resources/DMG/background.png "$stage/.background/background.png"
hdiutil create -quiet -volname "Dukou Local $version" -srcfolder "$stage" -fs HFS+ -format UDRW "$tmp/layout.dmg"
hdiutil attach -readwrite -noautoopen -nobrowse -plist "$tmp/layout.dmg" > "$tmp/mount.plist"
mount="$(python3 -c 'import sys,plistlib;print(next(v["mount-point"] for v in plistlib.load(sys.stdin.buffer)["system-entities"] if "mount-point" in v))' < "$tmp/mount.plist")"
[[ "$mount" == /Volumes/* && -d "$mount/渡口本地版.app" ]]
python3 - "$mount" <<'PY'
from pathlib import Path
from ds_store import DSStore
from mac_alias import Alias, Bookmark
import sys
volume=Path(sys.argv[1])
bg=str(volume/'.background/background.png')
with DSStore.open(str(volume/'.DS_Store'),'w+') as db:
    db['.']['bwsp']=dict(ShowStatusBar=False,ShowToolbar=False,ShowTabView=False,ShowPathbar=False,
                         ShowSidebar=False,SidebarWidth=0,WindowBounds='{{160, 140}, {660, 400}}')
    db['.']['icvp']=dict(viewOptionsVersion=1,backgroundType=2,backgroundImageAlias=Alias.for_file(bg).to_bytes(),
                         gridOffsetX=0.0,gridOffsetY=0.0,gridSpacing=100.0,arrangeBy='none',
                         showIconPreview=False,showItemInfo=False,labelOnBottom=True,textSize=13.0,iconSize=112.0)
    db['.']['pBBk']=Bookmark.for_file(bg)
    db['.']['vSrn']=('long',1)
    db['.']['vstl']=('type',b'icnv')
    db['渡口本地版.app']['Iloc']=(195,176)
    db['Applications']['Iloc']=(456,176)
PY
codesign --verify --deep --strict --all-architectures "$mount/渡口本地版.app"
hdiutil detach "$mount" -quiet
mount=""
hdiutil convert "$tmp/layout.dmg" -format UDZO -imagekey zlib-level=9 -o "$tmp/$out" -quiet
hdiutil verify "$tmp/$out" -quiet
mv "$tmp/$out" "dist/$out"
(cd dist && shasum -a 256 "$out" > "$out.sha256" && shasum -a 256 -c "$out.sha256")
