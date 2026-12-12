# PARROT2026_mitmproxy

Reduced dataset captured to check the functionality of PARROT v1.1 with mitmproxy. In v1.1 the mitmproxy CA certificate is installed automatically in the *system* trust store of the AVD (`MITM_CA_STORE=system`), and the apps are downloaded from Google Play and installed automatically.

* **DOI:** [10.5281/zenodo.25094176](https://doi.org/10.5281/zenodo.25094176)
* **Apps:** 53
* **Captures per app:** 1
* **Files per capture:** the traffic capture (`<package>_<date>_<duration>.pcap`) and its TLS key log (`sslkeylog_<package>_<date>_<duration>.txt`)
* **Network:** the container uses Docker's bridge network and tcpdump captures on the container's interface, so the PCAPs only contain the traffic of the AVD (and of mitmproxy on its behalf), not the traffic of the host computer

## Selection of the apps

The apps come from the list of the 80 apps of [PARROT2025_mitmproxy](PARROT2025_mitmproxy.md). The dataset contains 53 of them. The remaining 27 apps are not included:

| Reason | Apps | Packages |
|---|---|---|
| The capture failed | 2 | com.viettel.tv360 (3 s, 0 packets), vcc.mobilenewsreader.sohanews (2 s, 6 packets) |
| Installation failed: not available in the Spanish Google Play | 10 | com.riotgames.league.wildriftvn, com.shopee.vn, com.ss.android.ugc.trill, com.tencent.qqlivei18n.tw, com.vivavietnam.lotus, com.zing.mp3, mobi.mangatoon.comics.aphone, sg.bigo.hellotalk, vieon.phim.tv, vn.diijam.jammer |
| No longer in Google Play | 15 | com.bachtruyen, com.baohay24h.app, com.craftbox.jwapp.android, com.giaitri.tvviet, com.hahalolo.android.social, com.kaka.kakavideo, com.mobilemotion.dubsmash, com.nono.android, com.popsworldwide.popskids, com.sendo, com.sgiggle.production (Tango), com.toast.comico.vn, com.tvonline.tivi24h, io.pobble.sen.android, xyz.wmfall.phim |

**Replaced apps.** Two apps of PARROT2025_mitmproxy have been replaced by their current equivalent, so these packages are not in the 2025 list:

* `com.google.android.apps.meetings` (the old Google Meet app) → `com.google.android.apps.tachyon` (current Google Meet)
* `com.skype.raider` (Skype, discontinued) → `com.microsoft.teams` (Microsoft Teams)

## Trust in the mitmproxy certificate

With the CA in the system store, the apps trust the mitmproxy certificate, so their traffic can be decrypted. Some apps still reject it because they use certificate pinning.

**6 apps pin the certificate in all their own connections** (no connection to their own servers accepted the mitmproxy certificate):

| App | Package | Rejected connections | Pinning mechanism |
|---|---|---|---|
| Facebook | com.facebook.katana | 135 of 135 | Meta pin-set in the network security config |
| Messenger | com.facebook.orca | 90 of 90 | Meta pin-set in the network security config |
| Instagram | com.instagram.android | 61 of 61 | Meta pin-set in the network security config |
| X (Twitter) | com.twitter.android | 69 of 69 to api.x.com | 3 OkHttp pins in the code |
| LinkedIn | com.linkedin.android | 32 of 32 | Uses Cronet; no static pins found, so they are probably in native code |
| Zoom | us.zoom.videomeetings | 5 of 5 to zoom.us | Own native TLS stack |

**8 apps pin it only in their own API or in some endpoints** (the connections of third-party SDKs are accepted):

| App | Package | Rejected endpoints |
|---|---|---|
| Netflix | com.netflix.mediaclient | all of `*.netflix.com` |
| Pinterest | com.pinterest | `api.pinterest.com` and `pinimg` |
| Chotot | com.chotot.vn | `gateway.chotot.com` |
| Zalo | com.zing.zalo | `register.zaloapp.com` |
| Partying | com.imbb.oversea.android | `api.partying.tw` (10 pins in the code) |
| SoundCloud | com.soundcloud.android | `secure.*` (10 pins in the code) |
| Hago | com.yy.hiyo | 58 connections to IP addresses, without SNI |
| Likee | video.like | 86% of its bytes go through rejected TLS connections |

## Apps, versions and hashes

Version of each installed app (`versionName` and `versionCode`, from the `_app-info.txt` file of the capture) and SHA-256 of its base APK. The apps from Google Play are split APKs: the hash is that of the base APK (`<package>.apk`), without the `config.*` splits.

| # | Package | versionName | versionCode | SHA-256 (base APK) |
|---|---|---|---|---|
| 1 | app.sachnoi ‡ | 9.19 | 20992019 | `56eb698e29fb0987c6a72890aaa96056c9340945268e015f412ffca5f549e725` |
| 2 | bbc.mobile.news.ww ‡ | 2026.11.0 | 10007114 | `b296b0f5b389dc79a847af1b8c2d7728ff2085a54ae6f78ee28837c85a33a325` |
| 3 | com.azarlive.android ‡ | 7.16.0 | 3050 | `cb15c694fb30322b972d3b8857411c8ec5392e89659c8e2902996f298848a53f` |
| 4 | com.chess | 4.10.33-googleplay | 280151 | `0f025c7864713781025493355e8e8ea492eed44fa5f4aea57cd07dd47559aecb` ⚠️ |
| 5 | com.chotot.vn | 5.58.0 | 1055800 | `f048b524f751f85699999badcf5c13652bb8ab0d924ed45a9e3e7dd8fbae0b5f` |
| 6 | com.cnn.mobile.android.phone | 26.24.0 | 20579381 | `90e2b7b6b37831db461911afc88c4e5f7cb715661d3676c104689d93704f1152` |
| 7 | com.dts.freefireth | 1.132.1 | 2019121229 | `92459b5399e84c61cb10bae5af82d297bd1933a0017b61f07918f62a668b26ab` |
| 8 | com.facebook.katana | 589.0.0.103.55 | 707827143 | `aa2ea2ff193a47ad203a831c5602b55c40cda224aa2f4d128ef555a8c9966191` |
| 9 | com.facebook.orca | 589.0.0.118.98 | 347826169 | `f8a8dd9a16d47d1a06c66f06e59bbd89ab27134217d3cfba853e6497f2461955` |
| 10 | com.fplay.activity | 7.34.17 | 1594 | `5fb74f47abc9d3132313cb0ba74e40985875d2cea9662bc77f8910851be5348e` |
| 11 | com.google.android.apps.tachyon | 388.0.1032458725.duo.android_20261130.01_p0 | 7891583 | `b227676f3bccbac922eb644a6ff5cb02ac5b1bad80e65e2da46ad3422cf60b3e` |
| 12 | com.guardian | 6.243.23599 | 23599 | `070c5ccbf0feedd83577c6ea2a1f507a47102a5927f4d14ddbb5d1d6fb83159e` |
| 13 | com.hihuc.cchess.online | 8.3.0 | 199 | `1af98a5e14a75df14e8f695597ba8585ae4bad3ef46b3564d8a4faef42830614` |
| 14 | com.huya.nimo | 1.11.74 | 15942 | `7d6469cb857d7b5ad42cfd01ec79b4364b01a592a0c807186f35dd6e44284076` |
| 15 | com.imbb.oversea.android | 8.64.0 | 364 | `447e51132acccae332df106e101411db9b04f41fea8408f49538546523509129` |
| 16 | com.innersloth.spacemafia | 2026.12.1 | 7794 | `b87a8ef813b4b17e32445dcdcfe5fefe82a5d0c6371288c64bf9eedeb3fdebee` |
| 17 | com.instagram.android | 457.0.0.55.73 | 386314341 | `929a70350bc236955c0b944cdb595fee40184d46279b0ef5d0e1c6583e160967` |
| 18 | com.iqiyi.i18n | 8.11.5 | 733142 | `d0974c40dc5f382f51ccb26270262e56ae431a352ab9ff975e9d7b5aaf5b417e` |
| 19 | com.lazada.android | 8.12.0 | 5410 | `1feeb674dfb8922e56e4b22bac3968394fe5f36d05375ab79d9c2f3ef4c6179e` |
| 20 | com.linkedin.android | 4.1.1280 | 218800 | `dca96533ae8169a96f4f7dc739e7d1459e69c9ce66f575199b54d6266c09bda4` |
| 21 | com.microsoft.teams | 1416/1.0.0.2026213106 | 2026213165 | `0f6789e20d3c3b80afef3e868483eac080633cb97aa06f47c5641bb3c14f7d11` |
| 22 | com.netflix.mediaclient | 9.95.0 build 3 74836 | 74836 | `d81a052df2e7451a1fb7d6bc59aa491cc4da72d48c4e43260bb522216ebbdcd2` |
| 23 | com.pinterest | 14.46.0 | 14468010 | `7040822a2672627b49145a2ada6be63f84ebfa1d0b1a28169e38063da721d489` |
| 24 | com.quora.android | 3.2.47 | 30295 | `e47893c6194ecf74d2d3f2f206c8c6230bb163736c70322b6960f1955bf0b117` |
| 25 | com.radio.fmradio | 18.34.12 | 801 | `e6226ca39fef899edb6f59c02cf756f602f6b19c8fdcd258f88a36ce09f23b02` |
| 26 | com.reddit.frontpage | 2026.49.0 | 2649050 | `fa3e79cd9190330b21d71b73f57edb75b5174f3e9f2cb54fb02ea36449e4d00d` |
| 27 | com.snapchat.android | 14.35.1.0 | 332472 | `bb492c4d8aa0c1c0875369663238ae242f4609cd2a14653ad97c7b9f47f90f99` |
| 28 | com.soundcloud.android | 2026.12.04-release | 384070 | `d9796092210f847b8c1a54dd45b4ad395d0d81168cffad485f7d05539419eb4c` |
| 29 | com.spotify.music | 9.2.6.2785 | 149179431 | `2dd28de5ebcc0af6d9da582a3b8f7e7453e1bf6612c0064051adf4102de96762` |
| 30 | com.starmakerinteractive.starmaker | 9.25.0 | 85925002 | `01ae335919abba5666bac6f808935139d464059b496fd1f77fe4034cff807d8a` |
| 31 | com.ted.android | 8.0.14 | 5956 | `d557413c5a7f4c2c980501b02d42bd8a96d4fdcc69614b87b681e1db24708e93` |
| 32 | com.tencent.wesing | 6.4.0.1090 | 955 | `287d9f651c68978508f68d0ce82b05a358e8c9c4e350a27175941430cbb2a06e` |
| 33 | com.tinder | 17.46.1 | 17460123 | `a9ed0e8594076e8b21dc5c1e0b76c3a0a55cc78047cc4ddd53ac68b7ffc0b868` |
| 34 | com.topcv | 6.0.13 | 5000402 | `4ff951a46351b4426df02db0e57f72f333700cb86dd2203587ede623342ea039` |
| 35 | com.twitter.android | 12.50.0-prod.01 | 312500001 | `7b9e66683487e0a30f07913451418de79a421dca8d02f9ea6d66425f6a3adaf3` |
| 36 | com.yy.hiyo | 5.59.0 | 52670 | `4b6494e1bc01b2dd2358e5a5ba731896be944e668fe0f4eff102386b48a52093` |
| 37 | com.zing.zalo | 26.11.02 | 261102901 | `1fd7960e5b4f3dbfd3533a27723212560e1bb277fe6cad821eb09eb2cd099244` |
| 38 | fm.castbox.audiobook.radio.podcast | 11.27.0-261014339 | 261014339 | `9596fedbe1637560d619c065409b37c3395337a27d872562df0ce5835bce0166` |
| 39 | fr.playsoft.vnexpress | 9.9.5 | 558 | `4aca81b128f1cff67ffbf4d863e9d3d0f6a156c25262f9c38e42465a674b87cb` |
| 40 | me.mycake | 6.10.3 | 306100301 | `17100d497e2328f46bbfeea2b34d543bac2619667332824c7ded1e19a0ad7995` |
| 41 | mobi.mangatoon.novel.portuguese | 3.39.05 | 22595 | `9673aafecabc5752358b30f555e8a10f6f634160c09a42a45dd73bfe4521c9d5` |
| 42 | myradio.radio.fmradio.liveradio.radiostation | 1.02.16.0820 | 10358 | `967a20f09a2bb606d1639b4264745e792d4ed3f23ce93805861d355b2ceebd60` |
| 43 | org.telegram.messenger | 13.4.6 | 74211 | `7c2e315dd71ca44bd17e32badb36fd21ae3d14d8e531c6c9e716b74e257dcdca` |
| 44 | org.wikipedia | 50622-r-2026-12-02 | 50622 | `eabc4a5a8f7925f93d24b94c99c5c510304cd880c04165120ca25d2f49ea4961` |
| 45 | sg.bigo.live | 6.57.3 | 4189 | `f940c013bcf54ba0a3d92f84d43b2aedf5906e514ebd4d6bd768543516491178` |
| 46 | tv.twitch.android.app | 32.4.0 | 3204006 | `9e005792f025f07552a649533053046dab1156e48d46007f0dfd8a15a0dfd666` |
| 47 | us.zoom.videomeetings | 7.2.5.45052 | 6702050 | `cf02c3f65de432ddced6a67125c0cb82452e6869cc58757ea5e6a181217b0cb2` |
| 48 | video.like | 5.69.0 | 7658 | `cc52f85f0e4e7b35e356842834d81d92f91a7c5be6f9472c8bd186be7fdf7025` |
| 49 | vn.com.dantrinews.android | 4.9.0 | 4090001 | `e0feb2290a67d6567e1692fdaf7aad3c446f493d1341b961518391cfadc3d390` |
| 50 | vn.tiki.app.tikiandroid | 4.188.1 | 1701227 | `cb5c9c0b3c0af3dbd4886d6d19009bb12b213878a19f7199883bd0a586b88bc0` |
| 51 | vn.tuoitre.app | 5.0.20 | 2026032421 | `2074063a8be5d91f8f456bd6bccdc64b16558aad6036ab3ba0f2531457feeb00` |
| 52 | vn.vtv.vtvgo | 12.12.04 | 260942 | `6c1cc42a842b62e193ad433895215d0728dd9a2b4a37aae6097a92a99d0407d6` |
| 53 | wsj.reader_sp | 15.14.0.44975 | 710044975 | `e876cc37d5f658d7d67b88fc06fecad12df70cf24e3fcca3e9cea083750cbb26` |

‡ No `_app-info.txt` (captured before PARROT wrote it); version read from the saved APK, downloaded right before the capture.
⚠️ The hash is that of the APK downloaded again on 2026-12-10 (versionName 4.10.36, versionCode 280171); the APK of the captured version 4.10.33 was not kept, so its hash is not available.
