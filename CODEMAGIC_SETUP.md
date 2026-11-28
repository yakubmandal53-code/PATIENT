# Hasan Polyclinic Patient V5.1 on Codemagic

The full source archive contains the existing Android and ERP source plus the Codemagic configuration. For an existing V5.1 checkout, overlay the CI patch at the Git root. Its build changes are `codemagic.yaml` and `android/build.sh`. The YAML and `android/` folder must be siblings.

In Codemagic, add your test Android keystore under **Code signing identities → Android keystores**, with reference name `patient_v51_test`. To update an installed build in place, the APK must be signed with the same key as that installation. Keep the keystore outside Git.

Commit and push the workflow and build script together:

```sh
git add codemagic.yaml android/build.sh
git commit -m "Add first workflow"
git push
```

In the connected Codemagic app, select the pushed branch and click **Check for configuration file**. Select **Hasan Polyclinic Patient V5.1 Test APK**. The workflow builds a signed APK and puts it under **Artifacts**. It loads Android platform 35 and build-tools 35.0.0. The APK still connects to the staging ERP, where the existing Patient App server patch is needed.

The revised build script compiled and signed an APK locally. The signature and YAML parsing passed. The remote Codemagic workflow has yet to run.
