# Patient V5.1 staging APK rebuild

Replace the existing root-level `codemagic.yaml` with the file in this ZIP. The
previous Codemagic patch's `android/build.sh` must already be in the repository.
Commit and push the replacement YAML. In Codemagic, build the pushed branch using
**Hasan Polyclinic Patient V5.1 Test APK** and download the APK under **Artifacts**.

This workflow creates a temporary test signing key on each run. It does not
require a Codemagic signing identity. Install the APK on a clean test device or
Android profile. To update an installed copy in place or retain local test data
across updates, rebuild using the original matching signing key instead.
