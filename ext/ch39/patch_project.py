#!/usr/bin/env python3
"""Adds the ShelfWidget extension target to a COPY of the Shelf project (the JSON project file, project.xcproj).

This is what Xcode does when you choose File > New > Target > Widget Extension, plus the two
settings that the chapter asks you to change by hand (App Groups, and sharing one folder with both targets).
Only run it on the scratch copy that scripts/run_ext.sh builds. Usage: patch_project.py PATH/project.xcproj
"""
import json
import re
import sys

path = sys.argv[1]
text = open(path, encoding="utf-8").read()
# Xcode writes JSON with trailing commas, which strict JSON does not allow.
project = json.loads(re.sub(r",(\s*[}\]])", r"\1", text))

WIDGET = "ShelfWidget"
EMBED = "Embed Foundation Extensions"

# 1. The folders. "Shared" belongs to both targets, "ShelfWidget" only to the widget.
project["files"].insert(1, {"kind": "folder", "path": WIDGET, "target-membership": [WIDGET]})
project["files"].insert(1, {"kind": "folder", "path": "Shared", "target-membership": ["Shelf", WIDGET]})

# 2. The product of the widget (an .appex) is copied into the app's PlugIns folder.
for entry in project["files"]:
    if entry.get("kind") == "group" and entry.get("name") == "Products":
        entry["children"].append({
            "path": f"<PRODUCTS>/{WIDGET}.appex",
            "id": "000000000000000000000139",
            "type": "wrapper.app-extension",
            "index": False,
            "target-membership": [{"build-phase": f"Shelf/copy/{EMBED}", "header-preservation": "remove-on-copy"}],
        })

targets = {t["name"]: t for t in project["targets"]}

# 3. The app embeds the widget and depends on it, and uses the App Group entitlement.
app = targets["Shelf"]
app["build-phases"].append({"kind": "copy", "name": EMBED, "bundle-base-path": "plugins-directory", "relative-path": ""})
app.setdefault("dependencies", []).append(WIDGET)
app["build-settings"]["CODE_SIGN_ENTITLEMENTS"] = "Config/Shelf.entitlements"

# 4. The widget target itself.
project["targets"].append({
    "name": WIDGET,
    "id": "000000000000000100000139",
    "product": f"Products/{WIDGET}.appex",
    "product-type": "app-extension",
    "build-phases": ["compile-sources", "frameworks", "resources"],
    "build-settings": {
        "CODE_SIGN_ENTITLEMENTS": "Config/ShelfWidget.entitlements",
        "CODE_SIGN_STYLE": "Automatic",
        "CURRENT_PROJECT_VERSION": "1",
        "GENERATE_INFOPLIST_FILE": "YES",
        "INFOPLIST_FILE": "Config/ShelfWidget-Info.plist",
        "INFOPLIST_KEY_CFBundleDisplayName": "Shelf Widget",
        "LD_RUNPATH_SEARCH_PATHS": ["$(inherited)", "@executable_path/Frameworks", "@executable_path/../../Frameworks"],
        "MARKETING_VERSION": "1.0",
        "PRODUCT_BUNDLE_IDENTIFIER": "devplaceholder.$(PROJECT_UNIQUE_VALUE:identifier).Shelf.ShelfWidget",
        "PRODUCT_NAME": "$(TARGET_NAME)",
        "SDKROOT": "iphoneos",
        "SKIP_INSTALL": "YES",
        "STRING_CATALOG_GENERATE_SYMBOLS": "NO",
        "SWIFT_EMIT_LOC_STRINGS": "YES",
        "SWIFT_UPCOMING_FEATURE_MEMBER_IMPORT_VISIBILITY": "YES",
        "SWIFT_VERSION": "5.0",
        "TARGETED_DEVICE_FAMILY": "1,2",
    },
})

with open(path, "w", encoding="utf-8") as f:
    json.dump(project, f, indent=2)
    f.write("\n")
print(f"added target {WIDGET} to {path}")
