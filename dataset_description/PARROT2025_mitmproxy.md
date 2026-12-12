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
