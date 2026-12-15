# PARROT2025_mitmproxy

Dataset captured with PARROT v1.0, with the traffic intercepted by mitmproxy.

* **DOI:** [10.5281/zenodo.16368932](https://doi.org/10.5281/zenodo.16368932)
* **Apps:** 80
* **Captures per app:** 4 (320 captures in total)
* **Files per capture:** the traffic capture (`<package>_<date>_<duration>.pcap`) and its TLS key log (`sslkeylog_<package>_<date>_<duration>.txt`)
* **mitmproxy CA certificate:** installed by hand in the *user* trust store of the AVD (`MITM_CA_STORE=user`)

## App behavior under mitmproxy interception

Since Android 7, apps do not trust CAs from the user store unless their network security config allows it. Most apps therefore rejected the mitmproxy certificate, and their behavior during the capture was limited by the connection errors:

| # | Package Name | App Behavior |
|---|---|---|
| 1 | app.sachnoi | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 2 | bbc.mobile.news.ww | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 3 | com.azarlive.android | app freezes at launch |
| 4 | com.bachtruyen | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 5 | com.baohay24h.app | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 6 | com.chess | launching, navigation through the app and play off line but cannot play online or login |
| 7 | com.chotot.vn | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 8 | com.cnn.mobile.android.phone | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 9 | com.craftbox.jwapp.android | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 10 | com.dts.freefireth | app freezes at launch |
| 11 | com.facebook.katana | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 12 | com.facebook.orca | app freezes at launch |
| 13 | com.fplay.activity | launching and the app close automatically because connection error |
| 14 | com.giaitri.tvviet | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 15 | com.google.android.apps.meetings | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 16 | com.guardian | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 17 | com.hahalolo.android.social | app freezes at launch |
| 18 | com.hihuc.cchess.online | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 19 | com.huya.nimo | launching and the app close automatically |
| 20 | com.imbb.oversea.android | launching and the app close automatically |
| 21 | com.innersloth.spacemafia | launching and the app close automatically |
| 22 | com.instagram.android | launching, login and full navigation through the app |
| 23 | com.iqiyi.i18n | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 24 | com.kaka.kakavideo | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 25 | com.lazada.android | launching and navigation through the app but it does not load the content because of connection error |
| 26 | com.linkedin.android | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 27 | com.mobilemotion.dubsmash | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 28 | com.netflix.mediaclient | launching and the app close automatically because connection error |
| 29 | com.nono.android | launching and the app close automatically because connection error |
| 30 | com.pinterest | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 31 | com.popsworldwide.popskids | app freezes at launch |
| 32 | com.quora.android | app freezes at launch |
| 33 | com.radio.fmradio | launching and navigation through the app but it does not load the content because of connection error |
| 34 | com.reddit.frontpage | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 35 | com.riotgames.league.wildriftvn | app freezes at launch |
| 36 | com.sendo | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 37 | com.sgiggle.production | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 38 | com.shopee.vn | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 39 | com.skype.raider | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 40 | com.snapchat.android | launching and the app close automatically |
| 41 | com.soundcloud.android | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 42 | com.spotify.music | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 43 | com.ss.android.ugc.trill | launching and the app close automatically |
| 44 | com.starmakerinteractive.starmaker | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 45 | com.ted.android | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 46 | com.tencent.qqlivei18n.tw | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 47 | com.tencent.wesing | app freezes at launch |
| 48 | com.tinder | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 49 | com.toast.comico.vn | app freezes at launch |
| 50 | com.topcv | app freezes at launch |
| 51 | com.tvonline.tivi24h | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 52 | com.twitter.android | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 53 | com.viettel.tv360 | app freezes at launch |
| 54 | com.vivavietnam.lotus | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 55 | com.yy.hiyo | launching, first screen and the app close automatically |
| 56 | com.zing.mp3 | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 57 | com.zing.zalo | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 58 | fm.castbox.audiobook.radio.podcast | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 59 | fr.playsoft.vnexpress | launching and navigation through the app but it does not load the content because of connection error |
| 60 | io.pobble.sen.android | app freezes at launch |
| 61 | me.mycake | launching and the app close automatically because connection error |
| 62 | mobi.mangatoon.comics.aphone | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 63 | mobi.mangatoon.novel.portuguese | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 64 | myradio.radio.fmradio.liveradio.radiostation | launching and navigation through the app but it does not load the content because of connection error |
| 65 | org.telegram.messenger | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 66 | org.wikipedia | launching and navigation through the app but it does not load the content because of connection error |
| 67 | sg.bigo.hellotalk | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 68 | sg.bigo.live | launching, navigation through the app but cannot login and there are functions of the app that require login |
| 69 | tv.twitch.android.app | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 70 | us.zoom.videomeetings | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 71 | vcc.mobilenewsreader.sohanews | app freezes at launch |
| 72 | video.like | launching, navigation through the app but cannot login and there are functions of the app that require login |
| 73 | vieon.phim.tv | app freezes at launch |
| 74 | vn.com.dantrinews.android | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 75 | vn.diijam.jammer | launching and first screen but we cannot browse in the app due to connection errors in the login |
| 76 | vn.tiki.app.tikiandroid | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 77 | vn.tuoitre.app | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 78 | vn.vtv.vtvgo | app freezes at launch |
| 79 | wsj.reader_sp | launching, navigation through the app but it does not load the content and we cannot login because connection error |
| 80 | xyz.wmfall.phim | app freezes at launch |

## Apps, versions and hashes

Version of each app (`versionName` and `versionCode`) and SHA-256 of its APK.

| # | Package | versionName | versionCode | SHA-256 (APK) |
|---|---|---|---|---|
| 1 | app.sachnoi | 5.3.2 | 1720695205 | `dc4a4dda93f5f9f38e20743f16697ca32da973aee8aad1382d8925d4282204be` |
| 2 | bbc.mobile.news.ww | 8.0.4.1 | 10005941 | `52968cb3b2ed625cca15782daf837e4ab84ac5362cb8f62d905238b7c3e66b3f` |
| 3 | com.azarlive.android | 5.29.1 | 2038 | `31e7940c987431cc5d3a35913497f0a11c0ec3ec19f614161c460b5d4d73c929` |
| 4 | com.bachtruyen | 19.12.19 | 160 | `15d8b400689d65348f76f7107dbf59daaa2f23881ba031cf05ca70a05d3a5f03` |
| 5 | com.baohay24h.app | 3.17.6 | 438 | `8efe5ac7d75b514387679a2dca650fa0395c35d370d448498e407bb27bb50085` |
| 6 | com.chess | 4.7.6-googleplay | 264931 | `5ef7b7ce14610a39816cadf9ebad975ea376795493dba6d3f090e329575a40de` |
| 7 | com.chotot.vn | 4.68.1 | 1046801 | `42ec0a197b062c7cc87ff0e917de944b6355940ae04e51e465585a5a86d2e76e` |
| 8 | com.cnn.mobile.android.phone | 25.8.0 | 15624126 | `766fcc181282cf9ca4be1e6f3abe7c614c9e3f34c42f9c44c114a88441228cb2` |
| 9 | com.craftbox.jwapp.android | 3.0.0 | 25 | `354b17a461d2b6718300003b0ca68a29d57b98f4e91200490482686376d71030` |
| 10 | com.dts.freefireth | 1.109.1 | 2019118105 | `f26aee1739d294b4b77f1fb2e317248823ea4fc9bfc36e02f5a4027e97c319aa` |
| 11 | com.facebook.katana | 489.0.0.66.81 | 456819151 | `7a97d712147bdcc2d932bf22be62f40db34cad46c7434eb4c4befb2e2e408dbb` |
| 12 | com.facebook.orca | 483.0.0.62.109 | 326613807 | `bf1df30c463c093a4909d10aa5b3dd6ba71c6c66d1c5963ba0a804e9f199befb` |
| 13 | com.fplay.activity | 7.20.18 | 1424 | `f6d0193a2aa288afa6d059cb98f2463e07df21dc684aae1b764d732b9e37856a` |
| 14 | com.giaitri.tvviet | 1.6.1 | 52 | `e7dc3c652b9e09723f3a20c96ccbdd5a2739b5befcd87601b9ac2fe110381f98` |
| 15 | com.google.android.apps.meetings | 2024.06.23.645915839.Release | 4243034 | `53b30ada818e559c3d3664b4cb4eca829d4ead0a7c6945a8704f1c27541645da` |
| 16 | com.guardian | 6.142.20378 | 20378 | `0a55d960af982902052886fd710c6ec623222eae3d5e3d29c4fbfa76bf6ff0cf` |
| 17 | com.hahalolo.android.social | 4.1.4 | 463 | `40cda3b84ae9b561cb837bc1ecf21a3167fe6f2671b2efea83a6013ec395b4d1` |
| 18 | com.hihuc.cchess.online | 7.2.0 | 126 | `d601ff30d8c090c5c1ba171be62d6357e52eeb752b29ae529464ec3309a47bb8` |
| 19 | com.huya.nimo | 1.11.26 | 14061 | `0e9cc0508ea36dc37d0bf157884fd575ae51528fbf233cea95eacd695099afa4` |
| 20 | com.imbb.oversea.android | 8.18.0 | 287 | `38b934670e509c3d22530ea347b0bd7efa41f3f1d204f4c09d71b23d865a687f` |
| 21 | com.innersloth.spacemafia | 2025.3.31 | 5643 | `642fe923f976ecda1d56d5247cb9936334777d7777dec9e60003db66d9cf0dc8` |
| 22 | com.instagram.android | 354.2.0.47.100 | 375412532 | `8f14c8468bff1afa9300b049803376159ff556c99445cf7a06e60fdf5e122ecb` |
| 23 | com.iqiyi.i18n | 7.2.0 | 715422 | `3042a8f705c68fdd5009565e4fbd92e363b38d6a2f537ed95125fa7827a4e9fc` |
| 24 | com.kaka.kakavideo | 1.8.12 | 10812 | `7d1d1074fc83fda8f42e6977ae986a7d668a0444e33bf34cb2ce8748abddfcd6` |
| 25 | com.lazada.android | 7.53.0 | 4210 | `1d00c1450244f2d3a7e77282a20b15baabcb5565d4ba8dc9869eb57c2bbc1c08` |
| 26 | com.linkedin.android | 4.1.1067 | 197500 | `a1a37bc42c62a46a613c50886249617166e77090c91f5eaeafb85b68d97e08d2` |
| 27 | com.mobilemotion.dubsmash | 6.6.0 | 1061589 | `291607d4a537dbd8810630a597d86dd36c499480f42070f52afafc2bfb6e753f` |
| 28 | com.netflix.mediaclient | 9.15.1 build 11 62785 | 62785 | `3193fab6688a00a833614c769cde227624e75e9f5bcef2ff43aec6c8ebc64422` |
| 29 | com.nono.android | 10.4.7 | 697 | `5c92ff482f056f610bddda3996768d53e30163db3cf1ba0b6d138d555d761ed9` |
| 30 | com.pinterest | 13.18.0 | 13188020 | `fcd5c030751802454664447cbb115b20d055ba7554183e9f4d06e08bc0a8491a` |
| 31 | com.popsworldwide.popskids | 4.31.810 | 4347 | `bb9416dbdef880200bb7e19a0670837bd1ef68f4c308c98620aa2f0cb0f607f3` |
| 32 | com.quora.android | 3.2.28 | 2605 | `e2242add3fb7b83f5b444bd513a3ed15c6ac9d11923369b6675fc3c80fab8bef` |
| 33 | com.radio.fmradio | 18.0.4 | 673 | `571a78aa2beab3072104bb0e1da5166fc1c58d55c61f69f265dca89deb82185a` |
| 34 | com.reddit.frontpage | 2024.29.0 | 1747562 | `ad1dc76534503924878451d2021b1feec3f0f3e5467820661b506776648eae4a` |
| 35 | com.riotgames.league.wildriftvn | 5.0.0.7650 | 765064 | `650671ad2ab3dd9beeef71659184bd95c70cd88b57cd5419bbcc3c96d3b07848` |
| 36 | com.sendo | 4.0.46 | 672 | not available |
| 37 | com.sgiggle.production | 8.93.1744283942 | 1744286238 | `7937979e00a6ea568238c77f34047777b7c3cc8f7464a59bcc63654f8e67b851` |
| 38 | com.shopee.vn | 3.36.20 | 33620 | `047446c996b424b8fd8f65613d5968764282bf95e73f420003ffbb6ad8c799dd` |
| 39 | com.skype.raider | 8.132.0.201 | 1250181077 | `ce2b91db2a415846508928deef760c000764148995b2115ebfc2ba039684314d` |
| 40 | com.snapchat.android | 13.40.0.45 | 205772 | `661cfc72e9c385b9934ea8b40d1deb28ae305d43bf8b1d7c40ccefbc6af4413d` |
| 41 | com.soundcloud.android | 2024.06.25-release | 249080 | `6a68cfb6be7558ad8cc95d6121b3f6f250edf263c6cbcf1108263457816cf0f3` |
| 42 | com.spotify.music | 8.9.86.551 | 120327953 | `be9f80fa43dc0ac53226859ff6d661c86db259e5ab1a8dd22771aa8393b8475f` |
| 43 | com.ss.android.ugc.trill | 39.5.5 | 390505 | `e0b8dfe0726b3957f471188f3995e7e65d71015a5c1eb3031878601a6e590d6d` |
| 44 | com.starmakerinteractive.starmaker | 8.65.6 | 85865602 | `17e46f940ccf2c6f274f26ed7ef34654e6468d8086d4d397d3d82df2014f50e5` |
| 45 | com.ted.android | 7.5.42 | 4956 | `eaf119fab081cc688156eb477bf2a412b5aa40951571ca5d8a348c6752e9a578` |
| 46 | com.tencent.qqlivei18n.tw | 5.14.2.13000 | 13000 | `d02284555719833e2ccc7fce91a5801986906e4bf8429bcdd725f686e0b9d1f3` |
| 47 | com.tencent.wesing | 100.86.0.980 | 20000 | `be210296c981e8bfb5718eb4284edfd0d0ea61312d591566a237000d5b36ef4c` |
| 48 | com.tinder | 15.13.0 | 15130064 | `3d39a03cef4fed8415a15a7aa3a731c2b78bca0f205778ae92b29ceedb63ee55` |
| 49 | com.toast.comico.vn | 1.10.1 | 41 | `cb2a34b27e209ec1369a9f6e204d5f5ae6e61d8fedcc4eba5fb8ce07d951de3a` |
| 50 | com.topcv | 5.6.0 | 5000079 | `35e39734a631cec5d67f6e7703c916ee5ff5aef6c2de4ff5562e0d80f78330cf` |
| 51 | com.tvonline.tivi24h | 1.0.3 | 62 | `ce8e5f06ee7e306488100c20d895669fcf35b3f0d82e4fc5aa1ed04cffda0f16` |
| 52 | com.twitter.android | 10.88.1-release.0 | 310881000 | `90de50314f1c9cede3d7a678a8541d31f3faac4a8184924a00232f8f2549527f` |
| 53 | com.viettel.tv360 | 4.5.1 | 455 | `44228fbde49cb0286b499f3faa549191d02dc31414b4a2b1ded4cc96df82c4fd` |
| 54 | com.vivavietnam.lotus | 9.2.0.4 | 190 | `c5538f2070e8007f971c89f1c26d0729f5fc65577aa49aad73f12817c93b3494` |
| 55 | com.yy.hiyo | 5.25.1 | 47857 | `f2cbef5f3bc7f36466c8fb2eb91b3958cef9fa9292a0d91ad6c05590876b3f33` |
| 56 | com.zing.mp3 | 23.03.02X | 2303026 | `4d8e78c3fab418d4ea28c434cd8d0bd8ef5101af875a8c181fb736dd87e69f29` |
| 57 | com.zing.zalo | 21.12.01 | 82100598 | `96fadf71b99c1f940f6688cf520d180e286e03ae3f4f2285791fe45dda9729ea` |
| 58 | fm.castbox.audiobook.radio.podcast | 11.11.0-240205275 | 240205275 | `7ad6196f25341688ba7714d93a45adb1df28daaa55386d052b693aaa2cfaf91f` |
| 59 | fr.playsoft.vnexpress | 9.5.8 | 369 | `ad177ae2dcc0b8c0fda741766ffdd494058145927224d7afe8b91c719667fd4b` |
| 60 | io.pobble.sen.android | 1.0.107 | 158 | `743ee0f5056c6f0c096f9c192e478873abb9826ce3c58d23aa1eeac18c32e541` |
| 61 | me.mycake | 6.1.4 | 406010401 | `e37d69d1c2dd4ea1002a7c85f7729241601483176509417d8a18f834d765db2d` |
| 62 | mobi.mangatoon.comics.aphone | 3.24.05 | 21064 | `3ba1d02976c65b8123de9a59cfcdd94a2885b9198ee021dc78f07ff1f8461867` |
| 63 | mobi.mangatoon.novel.portuguese | 3.20.03 | 15385 | `24179379a7442fe511f19cd93329de18ec3349b2c404d9092a99da6d259a25d6` |
| 64 | myradio.radio.fmradio.liveradio.radiostation | 1.02.01.0114 | 10338 | `d8b10f51d46fc951df7aa35196408b53c494afe3f14a8ebc2ab7eac4eb4794bf` |
| 65 | org.telegram.messenger | 11.13.2 | 60609 | `3b2adab20c3dd2594c608886d2e2c6007f152b38fd9681d2e3d3a450e42b3454` |
| 66 | org.wikipedia | r/2.7.50524-r-2025-03-04 | 50524 | `ee327a6bbb1a2ec2dc670293e4d5b9900fecc19dd29f67a95deecb1b21d2c0a1` |
| 67 | sg.bigo.hellotalk | 5.48.2 | 1356 | `22e05a4ebf42a5bbfa81aaef11221e863a3f196275128711414c88da4a8262e3` |
| 68 | sg.bigo.live | 6.15.2 | 3459 | `cbabc87b292b7fb80654922c88a0e9b6f94610bd0aa9a9b87314a6ddf1eb7737` |
| 69 | tv.twitch.android.app | 20.2.1 | 2002016 | `6f7a5f7b066da7b06ec32a69e5c009d123a46629a3181e7382bd92bb1c117c19` |
| 70 | us.zoom.videomeetings | 6.4.3.28913 | 6604030 | `bc08a4069be8b4c82828019c8781cc935583bc4462233b64cd46576cec8887e3` |
| 71 | vcc.mobilenewsreader.sohanews | 5.3.8 | 581 | `4f6603d92ef96328327047e556472fdeee52beb699dad7984aed69de6bf8c46f` |
| 72 | video.like | 5.40.50 | 6955 | `e2c07c8ee706eacb4e2c426a6e6ac8072919b3ed42ca5fd600e62f1a85316759` |
| 73 | vieon.phim.tv | 30.5.8 | 2100009982 | `79b2474b5166773b95738939817894ba215590daca1a5f85fdcde1ac670a16e5` |
| 74 | vn.com.dantrinews.android | 2.2.2 | 202200 | `fa77dedfd31c8321739b6c46e7855ef7398b41626924fd1f364a9c76faabd462` |
| 75 | vn.diijam.jammer | 7.4.22 | 1181 | `fd11321a8634bb1be0b97277d7a4edb872b02688c655f20c20f4e3c961c021b8` |
| 76 | vn.tiki.app.tikiandroid | 4.149.0 | 1700646 | `35401d01e4b8f06f5253f80619696a52eeeb9a9817c726f34f761eb422e0105c` |
| 77 | vn.tuoitre.app | 5.0.2 | 2024062702 | `1807a33f6f9ca434edae5c863a7e06892721394e19b7dd7a894566b45c4d0a1a` |
| 78 | vn.vtv.vtvgo | 7.03.25-vtvgo | 192 | `f88ba4edf0a4c549c3797c6330a340487de2cff307141513ddba83f0f3cd8718` |
| 79 | wsj.reader_sp | 6.13.0.198 | 61300198 | `412208b286bc326cd3ed3a398c3b7221d477b8bf6ff8b18483d7aa95addf4c67` |
| 80 | xyz.wmfall.phim | 4.32 | 121 | `0c3aae5d7e48396817d14556c8aed816d79beda330f0b25be0848a3eea7c5d69` |
