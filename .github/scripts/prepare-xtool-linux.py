from pathlib import Path
import re

project = Path("ALVRClient.xcodeproj/project.pbxproj")
contents = project.read_text()
lines = contents.splitlines(keepends=True)

unsupported_resources = (".storyboard in Resources */", ".xcassets in Resources */")
removed = [line for line in lines if any(marker in line for marker in unsupported_resources)]
if not removed:
    raise SystemExit("No storyboard or asset catalog resource entries found to exclude.")

contents = "".join(line for line in lines if not any(marker in line for marker in unsupported_resources))
contents = re.sub(
    r"(?m)^\s*(?:ASSETCATALOG_COMPILER_[A-Z_]+|INFOPLIST_KEY_UILaunchStoryboardName)\s*=.*;\n",
    "",
    contents,
)
project.write_text(contents)
