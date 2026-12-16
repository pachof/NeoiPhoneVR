## ALVR for iOS (very unstable)
ALVR client implementation for iOS. <a href="https://github.com/kotleni/iPhoneVR/wiki/Troubleshooting">Troubleshooting</a>

### Whats implemented?
- [x] Basic streaming
- [x] Lobby with settings
- [ ] Cardboard support
    - [ ] Distorsion
    - [ ] QR code configuration
- [x] Battery state update
- [x] World Tracking
     - [x] AR Motion
     - [x] AR Orientation
- [ ] Render enchantments
    - [ ] Foveating encoding
    - [ ] Reprojection

### Building
See the [Building](https://github.com/alvr-org/alvr-visionos/wiki/Building) wiki page from alvr-visionos repo.

The xtool iOS artifact workflow runs on `ubuntu-latest`. Configure these
repository Actions secrets with private HTTPS download endpoints that accept
Bearer tokens: `XTOOL_DARWIN_SDK_URL`, `XTOOL_DARWIN_SDK_TOKEN`,
`XTOOL_METAL_INSTALLER_URL`, and `XTOOL_METAL_INSTALLER_TOKEN`. The first
endpoint must serve a `darwin.xtoolsdk` built for xtool 2.0.0-beta.2; the
second must serve Apple's Metal Developer Tools Windows installer. The Linux
build omits the app asset catalogs and launch storyboard because xtool does
not compile them on Linux.

### Screenshots
*Lobby UI with settings*<br>
<img src="https://github.com/kotleni/iPhoneVR/assets/38311102/012f84d1-cdb3-48dd-8b77-00680d4fda76" width=450>

*VRChat in action using this client*<br>
<img src="https://github.com/kotleni/alvr-iOS/assets/38311102/1fc1e214-ee9a-4277-9de6-a461c73596bb" width=450>
