#!/usr/bin/env python3
"""Generate Lunar.xcodeproj/project.pbxproj without requiring XcodeGen on macOS."""

from __future__ import annotations

import os
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROJECT_NAME = "Lunar"
OUT = ROOT / f"{PROJECT_NAME}.xcodeproj" / "project.pbxproj"

# Stable-ish IDs derived from names so regenerations stay readable.
def pid(name: str) -> str:
    return uuid.uuid5(uuid.NAMESPACE_URL, f"lunar.xcodeproj.{name}").hex[:24].upper()


# ---------------------------------------------------------------------------
# File inventory
# ---------------------------------------------------------------------------

SHARED_SOURCES = [
    "LunarShared/Sources/LunarConstants.swift",
    "LunarShared/Sources/UsageLimit.swift",
    "LunarShared/Sources/LimitStore.swift",
    "LunarShared/Sources/ShieldEnforcer.swift",
    "LunarShared/Sources/MonitoringService.swift",
]

APP_SOURCES = [
    "Lunar/LunarApp.swift",
    "Lunar/AppModel.swift",
    "Lunar/Theme/LunarTheme.swift",
    "Lunar/Views/RootView.swift",
    "Lunar/Views/AuthorizationView.swift",
    "Lunar/Views/HomeView.swift",
    "Lunar/Views/LimitEditorView.swift",
    "Lunar/Views/UsageReportView.swift",
]

MONITOR_SOURCES = ["LunarMonitor/DeviceActivityMonitorExtension.swift"]
REPORT_SOURCES = [
    "LunarReport/LunarReportExtension.swift",
    "LunarReport/UsageReportScene.swift",
    "LunarReport/UsageReportView.swift",
]
SHIELD_CONFIG_SOURCES = ["LunarShieldConfiguration/ShieldConfigurationExtension.swift"]
SHIELD_ACTION_SOURCES = ["LunarShieldAction/ShieldActionExtension.swift"]

TARGETS = {
    "LunarShared": {
        "product": "LunarShared.framework",
        "type": "framework",
        "bundle": "com.example.lunar.sharedkit",
        "sources": SHARED_SOURCES,
        "info": None,
        "entitlements": "LunarShared/LunarShared.entitlements",
        "frameworks": [
            "FamilyControls.framework",
            "ManagedSettings.framework",
            "DeviceActivity.framework",
            "Foundation.framework",
        ],
        "embed": False,
        "extension_api": True,
        "generate_info": True,
    },
    "Lunar": {
        "product": "Lunar.app",
        "type": "application",
        "bundle": "com.example.lunar",
        "sources": APP_SOURCES,
        "resources": ["Lunar/Assets.xcassets", "Lunar/PrivacyInfo.xcprivacy"],
        "info": "Lunar/Info.plist",
        "entitlements": "Lunar/Lunar.entitlements",
        "frameworks": [
            "SwiftUI.framework",
            "FamilyControls.framework",
            "ManagedSettings.framework",
            "DeviceActivity.framework",
        ],
        "deps": [
            "LunarShared",
            "LunarMonitor",
            "LunarReport",
            "LunarShieldConfiguration",
            "LunarShieldAction",
        ],
        "embed": False,
        "extension_api": False,
        "generate_info": False,
    },
    "LunarMonitor": {
        "product": "LunarMonitor.appex",
        "type": "app_extension",
        "bundle": "com.example.lunar.monitor",
        "sources": MONITOR_SOURCES,
        "info": "LunarMonitor/Info.plist",
        "entitlements": "LunarMonitor/LunarMonitor.entitlements",
        "frameworks": [
            "DeviceActivity.framework",
            "ManagedSettings.framework",
            "FamilyControls.framework",
        ],
        "deps": ["LunarShared"],
        "embed": True,
        "extension_api": True,
        "generate_info": False,
    },
    "LunarReport": {
        "product": "LunarReport.appex",
        "type": "app_extension",
        "bundle": "com.example.lunar.report",
        "sources": REPORT_SOURCES,
        "info": "LunarReport/Info.plist",
        "entitlements": "LunarReport/LunarReport.entitlements",
        "frameworks": [
            "DeviceActivity.framework",
            "FamilyControls.framework",
            "SwiftUI.framework",
        ],
        "deps": [],
        "embed": True,
        "extension_api": True,
        "generate_info": False,
    },
    "LunarShieldConfiguration": {
        "product": "LunarShieldConfiguration.appex",
        "type": "app_extension",
        "bundle": "com.example.lunar.shield-configuration",
        "sources": SHIELD_CONFIG_SOURCES,
        "info": "LunarShieldConfiguration/Info.plist",
        "entitlements": "LunarShieldConfiguration/LunarShieldConfiguration.entitlements",
        "frameworks": [
            "ManagedSettings.framework",
            "ManagedSettingsUI.framework",
            "UIKit.framework",
        ],
        "deps": [],
        "embed": True,
        "extension_api": True,
        "generate_info": False,
    },
    "LunarShieldAction": {
        "product": "LunarShieldAction.appex",
        "type": "app_extension",
        "bundle": "com.example.lunar.shield-action",
        "sources": SHIELD_ACTION_SOURCES,
        "info": "LunarShieldAction/Info.plist",
        "entitlements": "LunarShieldAction/LunarShieldAction.entitlements",
        "frameworks": ["ManagedSettings.framework"],
        "deps": [],
        "embed": True,
        "extension_api": True,
        "generate_info": False,
    },
}

PRODUCT_TYPE = {
    "framework": "com.apple.product-type.framework",
    "application": "com.apple.product-type.application",
    "app_extension": "com.apple.product-type.app-extension",
}


def file_ref_id(path: str) -> str:
    return pid(f"file:{path}")


def build_file_id(target: str, path: str) -> str:
    return pid(f"build:{target}:{path}")


def frameworks_phase_id(target: str) -> str:
    return pid(f"phase:frameworks:{target}")


def sources_phase_id(target: str) -> str:
    return pid(f"phase:sources:{target}")


def resources_phase_id(target: str) -> str:
    return pid(f"phase:resources:{target}")


def embed_phase_id(target: str) -> str:
    return pid(f"phase:embed:{target}")


def target_id(name: str) -> str:
    return pid(f"target:{name}")


def product_id(name: str) -> str:
    return pid(f"product:{name}")


def config_list_id(name: str) -> str:
    return pid(f"configlist:{name}")


def config_id(name: str, config: str) -> str:
    return pid(f"config:{name}:{config}")


def group_id(name: str) -> str:
    return pid(f"group:{name}")


def sdk_file_id(name: str) -> str:
    return pid(f"sdk:{name}")


def sdk_build_id(target: str, name: str) -> str:
    return pid(f"sdkbuild:{target}:{name}")


def dep_id(from_target: str, to_target: str) -> str:
    return pid(f"dep:{from_target}->{to_target}")


def embed_build_id(host: str, child: str) -> str:
    return pid(f"embed:{host}:{child}")


def main() -> None:
    # Validate sources exist
    for t in TARGETS.values():
        for src in t["sources"]:
            assert (ROOT / src).exists(), f"missing {src}"
        for res in t.get("resources", []):
            assert (ROOT / res).exists(), f"missing {res}"
        if t["info"]:
            assert (ROOT / t["info"]).exists(), f"missing {t['info']}"
        assert (ROOT / t["entitlements"]).exists(), f"missing {t['entitlements']}"

    objects: dict[str, str] = {}

    # Root groups
    main_group = group_id("main")
    products_group = group_id("products")
    frameworks_group = group_id("frameworks")

    # Collect all file refs
    all_paths: set[str] = set()
    for t in TARGETS.values():
        all_paths.update(t["sources"])
        all_paths.update(t.get("resources", []))
        if t["info"]:
            all_paths.add(t["info"])
        all_paths.add(t["entitlements"])

    file_refs = {}
    for path in sorted(all_paths):
        fid = file_ref_id(path)
        name = Path(path).name
        last = Path(path).suffix
        if path.endswith(".xcassets"):
            ftype = "folder.assetcatalog"
        elif last == ".swift":
            ftype = "sourcecode.swift"
        elif last == ".plist":
            ftype = "text.plist.xml"
        elif last == ".entitlements":
            ftype = "text.plist.entitlements"
        elif last == ".xcprivacy":
            ftype = "text.xml"
        else:
            ftype = "text"
        file_refs[path] = fid
        objects[fid] = (
            f"\t\t{fid} /* {name} */ = {{isa = PBXFileReference; lastKnownFileType = {ftype}; "
            f"path = {quote(Path(path).name)}; sourceTree = \"<group>\"; }};"
        )

    # SDK refs
    sdk_names = sorted({fw for t in TARGETS.values() for fw in t["frameworks"]})
    for sdk in sdk_names:
        sid = sdk_file_id(sdk)
        objects[sid] = (
            f"\t\t{sid} /* {sdk} */ = {{isa = PBXFileReference; lastKnownFileType = "
            f"wrapper.framework; name = {sdk}; path = System/Library/Frameworks/{sdk}; "
            f"sourceTree = SDKROOT; }};"
        )

    # Product refs
    for name, t in TARGETS.items():
        prid = product_id(name)
        if t["type"] == "framework":
            ftype = "wrapper.framework"
        elif t["type"] == "application":
            ftype = "wrapper.application"
        else:
            ftype = "wrapper.app-extension"
        explicit = {
            "framework": "framework",
            "application": "wrapper.application",
            "app_extension": "\"wrapper.app-extension\"",
        }[t["type"]]
        objects[prid] = (
            f"\t\t{prid} /* {t['product']} */ = {{isa = PBXFileReference; explicitFileType = {explicit}; "
            f"includeInIndex = 0; path = {t['product']}; sourceTree = BUILT_PRODUCTS_DIR; }};"
        )

    # Groups by folder
    def make_group(name: str, children_ids: list[str], path: str | None = None) -> str:
        gid = group_id(name if path is None else path or name)
        kids = "".join(f"\n\t\t\t\t{c}," for c in children_ids)
        path_line = f"\n\t\t\tpath = {quote(path)};" if path else ""
        objects[gid] = (
            f"\t\t{gid} /* {name} */ = {{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = ({kids}\n\t\t\t);"
            f"{path_line}\n\t\t\tsourceTree = \"<group>\";\n\t\t}};"
        )
        return gid

    # Nested source groups
    lunar_shared_src_children = [file_refs[p] + f" /* {Path(p).name} */" for p in SHARED_SOURCES]
    # rebuild without comment duplication — store raw ids with comments in children lists
    def children_for(paths: list[str]) -> list[str]:
        return [f"{file_refs[p]} /* {Path(p).name} */" for p in paths]

    shared_sources_group = make_group("Sources", children_for(SHARED_SOURCES), "Sources")
    shared_group = make_group(
        "LunarShared",
        [
            f"{shared_sources_group} /* Sources */",
            f"{file_refs['LunarShared/LunarShared.entitlements']} /* LunarShared.entitlements */",
        ],
        "LunarShared",
    )

    theme_group = make_group("Theme", children_for(["Lunar/Theme/LunarTheme.swift"]), "Theme")
    views_group = make_group(
        "Views",
        children_for(
            [
                "Lunar/Views/RootView.swift",
                "Lunar/Views/AuthorizationView.swift",
                "Lunar/Views/HomeView.swift",
                "Lunar/Views/LimitEditorView.swift",
                "Lunar/Views/UsageReportView.swift",
            ]
        ),
        "Views",
    )
    lunar_group = make_group(
        "Lunar",
        [
            f"{file_refs['Lunar/LunarApp.swift']} /* LunarApp.swift */",
            f"{file_refs['Lunar/AppModel.swift']} /* AppModel.swift */",
            f"{theme_group} /* Theme */",
            f"{views_group} /* Views */",
            f"{file_refs['Lunar/Assets.xcassets']} /* Assets.xcassets */",
            f"{file_refs['Lunar/PrivacyInfo.xcprivacy']} /* PrivacyInfo.xcprivacy */",
            f"{file_refs['Lunar/Info.plist']} /* Info.plist */",
            f"{file_refs['Lunar/Lunar.entitlements']} /* Lunar.entitlements */",
        ],
        "Lunar",
    )

    monitor_group = make_group(
        "LunarMonitor",
        children_for(MONITOR_SOURCES)
        + [
            f"{file_refs['LunarMonitor/Info.plist']} /* Info.plist */",
            f"{file_refs['LunarMonitor/LunarMonitor.entitlements']} /* LunarMonitor.entitlements */",
        ],
        "LunarMonitor",
    )
    report_group = make_group(
        "LunarReport",
        children_for(REPORT_SOURCES)
        + [
            f"{file_refs['LunarReport/Info.plist']} /* Info.plist */",
            f"{file_refs['LunarReport/LunarReport.entitlements']} /* LunarReport.entitlements */",
        ],
        "LunarReport",
    )
    shield_cfg_group = make_group(
        "LunarShieldConfiguration",
        children_for(SHIELD_CONFIG_SOURCES)
        + [
            f"{file_refs['LunarShieldConfiguration/Info.plist']} /* Info.plist */",
            f"{file_refs['LunarShieldConfiguration/LunarShieldConfiguration.entitlements']} /* LunarShieldConfiguration.entitlements */",
        ],
        "LunarShieldConfiguration",
    )
    shield_act_group = make_group(
        "LunarShieldAction",
        children_for(SHIELD_ACTION_SOURCES)
        + [
            f"{file_refs['LunarShieldAction/Info.plist']} /* Info.plist */",
            f"{file_refs['LunarShieldAction/LunarShieldAction.entitlements']} /* LunarShieldAction.entitlements */",
        ],
        "LunarShieldAction",
    )

    products_children = [
        f"{product_id(n)} /* {TARGETS[n]['product']} */" for n in TARGETS
    ]
    objects[products_group] = (
        f"\t\t{products_group} /* Products */ = {{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = ("
        + "".join(f"\n\t\t\t\t{c}," for c in products_children)
        + "\n\t\t\t);\n\t\t\tname = Products;\n\t\t\tsourceTree = \"<group>\";\n\t\t};"
    )

    frameworks_children = [f"{sdk_file_id(s)} /* {s} */" for s in sdk_names]
    objects[frameworks_group] = (
        f"\t\t{frameworks_group} /* Frameworks */ = {{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = ("
        + "".join(f"\n\t\t\t\t{c}," for c in frameworks_children)
        + "\n\t\t\t);\n\t\t\tname = Frameworks;\n\t\t\tsourceTree = \"<group>\";\n\t\t};"
    )

    project_yml_id = file_ref_id("project.yml")
    objects[project_yml_id] = (
        f"\t\t{project_yml_id} /* project.yml */ = {{isa = PBXFileReference; lastKnownFileType = text.yaml; "
        f"path = project.yml; sourceTree = \"<group>\"; }};"
    )
    readme_id = file_ref_id("README.md")
    objects[readme_id] = (
        f"\t\t{readme_id} /* README.md */ = {{isa = PBXFileReference; lastKnownFileType = net.daringfireball.markdown; "
        f"path = README.md; sourceTree = \"<group>\"; }};"
    )

    objects[main_group] = (
        f"\t\t{main_group} = {{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = ("
        f"\n\t\t\t\t{shared_group} /* LunarShared */,"
        f"\n\t\t\t\t{lunar_group} /* Lunar */,"
        f"\n\t\t\t\t{monitor_group} /* LunarMonitor */,"
        f"\n\t\t\t\t{report_group} /* LunarReport */,"
        f"\n\t\t\t\t{shield_cfg_group} /* LunarShieldConfiguration */,"
        f"\n\t\t\t\t{shield_act_group} /* LunarShieldAction */,"
        f"\n\t\t\t\t{frameworks_group} /* Frameworks */,"
        f"\n\t\t\t\t{products_group} /* Products */,"
        f"\n\t\t\t\t{project_yml_id} /* project.yml */,"
        f"\n\t\t\t\t{readme_id} /* README.md */,"
        "\n\t\t\t);\n\t\t\tsourceTree = \"<group>\";\n\t\t};"
    )

    # Build files + phases + targets
    native_targets = []
    for name, t in TARGETS.items():
        tid = target_id(name)
        native_targets.append(f"{tid} /* {name} */")

        # Source build files
        src_build_entries = []
        for path in t["sources"]:
            bid = build_file_id(name, path)
            objects[bid] = (
                f"\t\t{bid} /* {Path(path).name} in Sources */ = {{isa = PBXBuildFile; "
                f"fileRef = {file_refs[path]} /* {Path(path).name} */; }};"
            )
            src_build_entries.append(f"{bid} /* {Path(path).name} in Sources */")

        sph = sources_phase_id(name)
        objects[sph] = (
            f"\t\t{sph} /* Sources */ = {{\n\t\t\tisa = PBXSourcesBuildPhase;\n\t\t\tbuildActionMask = 2147483647;"
            f"\n\t\t\tfiles = ("
            + "".join(f"\n\t\t\t\t{e}," for e in src_build_entries)
            + "\n\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t};"
        )

        # Frameworks build files
        fw_entries = []
        for fw in t["frameworks"]:
            bid = sdk_build_id(name, fw)
            objects[bid] = (
                f"\t\t{bid} /* {fw} in Frameworks */ = {{isa = PBXBuildFile; "
                f"fileRef = {sdk_file_id(fw)} /* {fw} */; }};"
            )
            fw_entries.append(f"{bid} /* {fw} in Frameworks */")

        # Link dependent products
        for dep in t.get("deps", []):
            bid = pid(f"link:{name}:{dep}")
            objects[bid] = (
                f"\t\t{bid} /* {TARGETS[dep]['product']} in Frameworks */ = {{isa = PBXBuildFile; "
                f"fileRef = {product_id(dep)} /* {TARGETS[dep]['product']} */; }};"
            )
            fw_entries.append(f"{bid} /* {TARGETS[dep]['product']} in Frameworks */")

        fph = frameworks_phase_id(name)
        objects[fph] = (
            f"\t\t{fph} /* Frameworks */ = {{\n\t\t\tisa = PBXFrameworksBuildPhase;"
            f"\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = ("
            + "".join(f"\n\t\t\t\t{e}," for e in fw_entries)
            + "\n\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t};"
        )

        # Resources
        phases = [f"{sph} /* Sources */", f"{fph} /* Frameworks */"]
        if t.get("resources"):
            res_entries = []
            for res in t["resources"]:
                bid = build_file_id(name, res)
                objects[bid] = (
                    f"\t\t{bid} /* {Path(res).name} in Resources */ = {{isa = PBXBuildFile; "
                    f"fileRef = {file_refs[res]} /* {Path(res).name} */; }};"
                )
                res_entries.append(f"{bid} /* {Path(res).name} in Resources */")
            rph = resources_phase_id(name)
            objects[rph] = (
                f"\t\t{rph} /* Resources */ = {{\n\t\t\tisa = PBXResourcesBuildPhase;"
                f"\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = ("
                + "".join(f"\n\t\t\t\t{e}," for e in res_entries)
                + "\n\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t};"
            )
            phases.append(f"{rph} /* Resources */")

        # Embed extensions into app
        if name == "Lunar":
            embed_entries = []
            for child in ["LunarMonitor", "LunarReport", "LunarShieldConfiguration", "LunarShieldAction"]:
                bid = embed_build_id(name, child)
                objects[bid] = (
                    f"\t\t{bid} /* {TARGETS[child]['product']} in Embed Foundation Extensions */ = "
                    f"{{isa = PBXBuildFile; fileRef = {product_id(child)} /* {TARGETS[child]['product']} */; "
                    f"settings = {{ATTRIBUTES = (RemoveHeadersOnCopy, ); }}; }};"
                )
                embed_entries.append(
                    f"{bid} /* {TARGETS[child]['product']} in Embed Foundation Extensions */"
                )
            # Also embed shared framework
            fw_embed = embed_build_id(name, "LunarShared")
            objects[fw_embed] = (
                f"\t\t{fw_embed} /* LunarShared.framework in Embed Frameworks */ = "
                f"{{isa = PBXBuildFile; fileRef = {product_id('LunarShared')} /* LunarShared.framework */; "
                f"settings = {{ATTRIBUTES = (CodeSignOnCopy, RemoveHeadersOnCopy, ); }}; }};"
            )
            eph = embed_phase_id(name)
            objects[eph] = (
                f"\t\t{eph} /* Embed Foundation Extensions */ = {{\n\t\t\tisa = PBXCopyFilesBuildPhase;"
                f"\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tdstPath = \"\";"
                f"\n\t\t\tdstSubfolderSpec = 13;\n\t\t\tfiles = ("
                + "".join(f"\n\t\t\t\t{e}," for e in embed_entries)
                + "\n\t\t\t);\n\t\t\tname = \"Embed Foundation Extensions\";"
                + "\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t};"
            )
            eph_fw = pid("phase:embedfw:Lunar")
            objects[eph_fw] = (
                f"\t\t{eph_fw} /* Embed Frameworks */ = {{\n\t\t\tisa = PBXCopyFilesBuildPhase;"
                f"\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tdstPath = \"\";"
                f"\n\t\t\tdstSubfolderSpec = 10;\n\t\t\tfiles = ("
                f"\n\t\t\t\t{fw_embed} /* LunarShared.framework in Embed Frameworks */,"
                "\n\t\t\t);\n\t\t\tname = \"Embed Frameworks\";"
                "\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t};"
            )
            phases.extend([f"{eph} /* Embed Foundation Extensions */", f"{eph_fw} /* Embed Frameworks */"])

        # Dependencies
        dep_list = []
        for dep in t.get("deps", []):
            did = dep_id(name, dep)
            objects[did] = (
                f"\t\t{did} /* PBXTargetDependency */ = {{isa = PBXTargetDependency; "
                f"target = {target_id(dep)} /* {dep} */; "
                f"targetProxy = {pid(f'proxy:{name}:{dep}')} /* PBXContainerItemProxy */; }};"
            )
            proxy = pid(f"proxy:{name}:{dep}")
            objects[proxy] = (
                f"\t\t{proxy} /* PBXContainerItemProxy */ = {{isa = PBXContainerItemProxy;"
                f"\n\t\t\tcontainerPortal = {pid('project')} /* Project object */;"
                f"\n\t\t\tproxyType = 1;\n\t\t\tremoteGlobalIDString = {target_id(dep)};"
                f"\n\t\t\tremoteInfo = {dep};\n\t\t}};"
            )
            dep_list.append(f"{did} /* PBXTargetDependency */")

        # Build configs
        for cfg in ("Debug", "Release"):
            cid = config_id(name, cfg)
            settings = base_settings(name, t, cfg)
            objects[cid] = (
                f"\t\t{cid} /* {cfg} */ = {{\n\t\t\tisa = XCBuildConfiguration;\n\t\t\tbuildSettings = {{"
                + settings
                + f"\n\t\t\t}};\n\t\t\tname = {cfg};\n\t\t}};"
            )

        clid = config_list_id(name)
        objects[clid] = (
            f"\t\t{clid} /* Build configuration list for PBXNativeTarget \"{name}\" */ = {{"
            f"\n\t\t\tisa = XCConfigurationList;\n\t\t\tbuildConfigurations = ("
            f"\n\t\t\t\t{config_id(name, 'Debug')} /* Debug */,"
            f"\n\t\t\t\t{config_id(name, 'Release')} /* Release */,"
            "\n\t\t\t);\n\t\t\tdefaultConfigurationIsVisible = 0;"
            "\n\t\t\tdefaultConfigurationName = Release;\n\t\t};"
        )

        objects[tid] = (
            f"\t\t{tid} /* {name} */ = {{\n\t\t\tisa = PBXNativeTarget;"
            f"\n\t\t\tbuildConfigurationList = {clid} /* Build configuration list for PBXNativeTarget \"{name}\" */;"
            f"\n\t\t\tbuildPhases = ("
            + "".join(f"\n\t\t\t\t{p}," for p in phases)
            + "\n\t\t\t);\n\t\t\tbuildRules = (\n\t\t\t);"
            f"\n\t\t\tdependencies = ("
            + "".join(f"\n\t\t\t\t{d}," for d in dep_list)
            + f"\n\t\t\t);\n\t\t\tname = {name};\n\t\t\tproductName = {name};"
            f"\n\t\t\tproductReference = {product_id(name)} /* {t['product']} */;"
            f"\n\t\t\tproductType = \"{PRODUCT_TYPE[t['type']]}\";\n\t\t}};"
        )

    # Project-level configs
    for cfg in ("Debug", "Release"):
        cid = config_id("PROJECT", cfg)
        objects[cid] = project_config(cfg)

    pcl = config_list_id("PROJECT")
    objects[pcl] = (
        f"\t\t{pcl} /* Build configuration list for PBXProject \"{PROJECT_NAME}\" */ = {{"
        f"\n\t\t\tisa = XCConfigurationList;\n\t\t\tbuildConfigurations = ("
        f"\n\t\t\t\t{config_id('PROJECT', 'Debug')} /* Debug */,"
        f"\n\t\t\t\t{config_id('PROJECT', 'Release')} /* Release */,"
        "\n\t\t\t);\n\t\t\tdefaultConfigurationIsVisible = 0;"
        "\n\t\t\tdefaultConfigurationName = Release;\n\t\t};"
    )

    project = pid("project")
    objects[project] = (
        f"\t\t{project} /* Project object */ = {{\n\t\t\tisa = PBXProject;"
        f"\n\t\t\tattributes = {{\n\t\t\t\tBuildIndependentTargetsInParallel = 1;"
        f"\n\t\t\t\tLastSwiftUpdateCheck = 1500;\n\t\t\t\tLastUpgradeCheck = 1500;"
        f"\n\t\t\t\tTargetAttributes = {{"
        + "".join(
            f"\n\t\t\t\t\t{target_id(n)} = {{\n\t\t\t\t\t\tCreatedOnToolsVersion = 15.0;\n\t\t\t\t\t}};"
            for n in TARGETS
        )
        + "\n\t\t\t\t};\n\t\t\t};"
        f"\n\t\t\tbuildConfigurationList = {pcl} /* Build configuration list for PBXProject \"{PROJECT_NAME}\" */;"
        f"\n\t\t\tcompatibilityVersion = \"Xcode 14.0\";"
        f"\n\t\t\tdevelopmentRegion = en;\n\t\t\thasScannedForEncodings = 0;"
        f"\n\t\t\tknownRegions = (\n\t\t\t\ten,\n\t\t\t\tBase,\n\t\t\t);"
        f"\n\t\t\tmainGroup = {main_group};"
        f"\n\t\t\tproductRefGroup = {products_group} /* Products */;"
        f"\n\t\t\tprojectDirPath = \"\";\n\t\t\tprojectRoot = \"\";"
        f"\n\t\t\ttargets = ("
        + "".join(f"\n\t\t\t\t{t}," for t in native_targets)
        + "\n\t\t\t);\n\t\t};"
    )

    # Scheme
    scheme_dir = ROOT / f"{PROJECT_NAME}.xcodeproj" / "xcshareddata" / "xcschemes"
    scheme_dir.mkdir(parents=True, exist_ok=True)
    (scheme_dir / "Lunar.xcscheme").write_text(scheme_xml(), encoding="utf-8")

    # Write pbxproj
    ordered = [project] + [k for k in objects if k != project]
    body = "// !$*UTF8*$!\n{\n\tarchiveVersion = 1;\n\tclasses = {\n\t};\n\tobjectVersion = 56;\n\tobjects = {\n\n"
    body += "\n".join(objects[k] for k in ordered)
    body += f"\n\t}};\n\trootObject = {project} /* Project object */;\n}}\n"

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(body, encoding="utf-8")
    print(f"Wrote {OUT}")


def quote(s: str) -> str:
    if any(c in s for c in " -+"):
        return f'"{s}"'
    return s


def base_settings(name: str, t: dict, cfg: str) -> str:
    lines = {
        "CODE_SIGN_STYLE": "Automatic",
        "CURRENT_PROJECT_VERSION": "1",
        "DEVELOPMENT_TEAM": '""',
        "GENERATE_INFOPLIST_FILE": "YES" if t["generate_info"] else "NO",
        "MARKETING_VERSION": "1.0.0",
        "PRODUCT_BUNDLE_IDENTIFIER": t["bundle"],
        "PRODUCT_NAME": f"\"$(TARGET_NAME)\"",
        "SWIFT_EMIT_LOC_STRINGS": "YES",
        "SWIFT_VERSION": "5.0",
        "TARGETED_DEVICE_FAMILY": '"1,2"',
        "CODE_SIGN_ENTITLEMENTS": t["entitlements"],
    }
    if t["info"]:
        lines["INFOPLIST_FILE"] = t["info"]
    if t["extension_api"]:
        lines["APPLICATION_EXTENSION_API_ONLY"] = "YES"
    if t["type"] == "framework":
        lines.update(
            {
                "DEFINES_MODULE": "YES",
                "DYLIB_COMPATIBILITY_VERSION": "1",
                "DYLIB_CURRENT_VERSION": "1",
                "DYLIB_INSTALL_NAME_BASE": '"@rpath"',
                "INSTALL_PATH": '"$(LOCAL_LIBRARY_DIR)/Frameworks"',
                "LD_RUNPATH_SEARCH_PATHS": '"$(inherited) @executable_path/Frameworks @loader_path/Frameworks"',
                "SKIP_INSTALL": "YES",
                "VERSIONING_SYSTEM": '"apple-generic"',
            }
        )
    if t["type"] == "application":
        lines.update(
            {
                "ASSETCATALOG_COMPILER_APPICON_NAME": "AppIcon",
                "ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME": "AccentColor",
                "LD_RUNPATH_SEARCH_PATHS": '"$(inherited) @executable_path/Frameworks"',
                "SUPPORTS_XR_DESIGNED_FOR_IPHONE_IPAD": "NO",
            }
        )
    if t["type"] == "app_extension":
        lines.update(
            {
                "LD_RUNPATH_SEARCH_PATHS": '"$(inherited) @executable_path/Frameworks @executable_path/../../Frameworks"',
                "SKIP_INSTALL": "YES",
            }
        )
    if cfg == "Debug":
        lines["DEBUG_INFORMATION_FORMAT"] = "dwarf"
        lines["SWIFT_OPTIMIZATION_LEVEL"] = '"-Onone"'
        lines["MTL_ENABLE_DEBUG_INFO"] = "INCLUDE_SOURCE"
        lines["ONLY_ACTIVE_ARCH"] = "YES"
    else:
        lines["DEBUG_INFORMATION_FORMAT"] = '"dwarf-with-dsym"'
        lines["SWIFT_COMPILATION_MODE"] = "wholemodule"
        lines["VALIDATE_PRODUCT"] = "YES"

    return "".join(f"\n\t\t\t\t{k} = {v};" for k, v in lines.items())


def project_config(cfg: str) -> str:
    common = """
				ALWAYS_SEARCH_USER_PATHS = NO;
				CLANG_ENABLE_MODULES = YES;
				CLANG_ENABLE_OBJC_ARC = YES;
				COPY_PHASE_STRIP = NO;
				ENABLE_STRICT_OBJC_MSGSEND = YES;
				GCC_C_LANGUAGE_STANDARD = gnu17;
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				SDKROOT = iphoneos;
				SWIFT_VERSION = 5.0;
"""
    if cfg == "Debug":
        extra = """
				DEBUG_INFORMATION_FORMAT = dwarf;
				ENABLE_TESTABILITY = YES;
				GCC_DYNAMIC_NO_PIC = NO;
				GCC_OPTIMIZATION_LEVEL = 0;
				GCC_PREPROCESSOR_DEFINITIONS = (
					"DEBUG=1",
					"$(inherited)",
				);
				MTL_ENABLE_DEBUG_INFO = INCLUDE_SOURCE;
				ONLY_ACTIVE_ARCH = YES;
				SWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG $(inherited)";
				SWIFT_OPTIMIZATION_LEVEL = "-Onone";
"""
    else:
        extra = """
				DEBUG_INFORMATION_FORMAT = "dwarf-with-dsym";
				ENABLE_NS_ASSERTIONS = NO;
				MTL_ENABLE_DEBUG_INFO = NO;
				SWIFT_COMPILATION_MODE = wholemodule;
				VALIDATE_PRODUCT = YES;
"""
    return (
        f"\t\t{config_id('PROJECT', cfg)} /* {cfg} */ = {{\n\t\t\tisa = XCBuildConfiguration;"
        f"\n\t\t\tbuildSettings = {{{common}{extra}\t\t\t}};\n\t\t\tname = {cfg};\n\t\t}};"
    )


def scheme_xml() -> str:
    lunar = target_id("Lunar")
    return f"""<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "1500"
   version = "1.7">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{lunar}"
               BuildableName = "Lunar.app"
               BlueprintName = "Lunar"
               ReferencedContainer = "container:Lunar.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      shouldUseLaunchSchemeArgsEnv = "YES"
      shouldAutocreateTestPlan = "YES">
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{lunar}"
            BuildableName = "Lunar.app"
            BlueprintName = "Lunar"
            ReferencedContainer = "container:Lunar.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Release"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useCustomWorkingDirectory = "NO"
      debugDocumentVersioning = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{lunar}"
            BuildableName = "Lunar.app"
            BlueprintName = "Lunar"
            ReferencedContainer = "container:Lunar.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction
      buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction
      buildConfiguration = "Release"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
"""


if __name__ == "__main__":
    main()
