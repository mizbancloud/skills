---
name: mizbancloud-live-vod
description: Use for MizbanCloud live streaming («پخش زنده») and VOD («ویدیوی ابری») — RTMP/SRT ingest, OBS settings, latency and Low-Latency HLS, recording to VOD, uploading and transcoding videos, players and embeds, signed links and download protection, and viewer analytics.
---

# MizbanCloud live streaming and VOD

Docs: https://docs.mizbancloud.com/live/overview · API: https://docs.mizbancloud.com/api/live (base `/v1/live/service`).
Live and VOD share channels, plans and quotas. MCP: `list_channels`, `list_videos` (archives of a channel), `api_get`.

## Live

- Ingest with **RTMP or SRT** from OBS, vMix, FFmpeg or any encoder. RTMP URL form:
  `rtmp://push.ir-teh01.live.mizbanlive.com:1935/live/<stream key>` — in OBS put everything before the key in *Server*
  and the key in *Stream Key*. Take the exact address and key of the channel from the panel; **never paste a stream key
  into chat, logs or code** — anyone with it can broadcast on the channel.
- Pull input is also possible: RTMP, RTSP, SRT or HTTP sources.
- Encoder settings: keyframe interval **2 s**, CBR, bitrate well below the measured upload speed (rule of thumb ≤ 70%).
  Highest input quality by plan: 720p30 on Free/Economy/Business, 1080p60 on Professional/Organisation.
- Output: HLS and DASH, up to 8 simultaneous qualities (1/2/3/5/8 by plan), **Low-Latency HLS** mode for interaction.
  Latency trade-off: lower latency = less buffer against network jitter.
- Recording on every plan (also manual partial recording); recordings become VOD videos of the same channel.
  DVR (time-shift): 0/10/20/40/120 minutes by plan.
- Security: IP and password restriction from Business; signed links from Professional; dedicated domain/IP on Organisation.
- Unlimited concurrent viewers; delivered through the CDN; AI content review of streams.

## VOD

- Upload: up to 5 GB per file, 1 s to 6 h, formats mp4, m4v, mov, mkv, avi, 3gp, mpeg, mpg, webm (must have a video
  track); codecs H.264, H.265, VP9, AV1; source up to 8K. **Resumable upload (tus)** and import from a direct URL;
  up to 10 uploads at a time.
- Output: HLS, DASH and MP4, up to three qualities (1080p, 720p, 480p), never upscaled above the source, plus a thumbnail
  and a timeline preview. AI content review before publishing.
- Player: iframe embed, or HLS/DASH URLs for hls.js, ExoPlayer, AVPlayer; player profile (colour, logo, speed,
  picture-in-picture, 16:9 to 9:16); subtitles and watermark from Economy; multiple audio tracks and custom player from
  Business; pre-roll from Professional.
- **Signed links** (HMAC-SHA256 token, 60 s – 7 days, optionally bound to the viewer IP, signed on your own server):
  Professional and Organisation. Do not claim DRM.
- Storage is counted in **hours of video**, not bytes; watch hours have a monthly quota per plan; overage is charged hourly.

## Analytics

Peak concurrent and unique viewers, watch hours, traffic, country, browser, device, referrers and the share of each
quality (`api_get` on the analytics endpoints; docs: https://docs.mizbancloud.com/live/analytics).

## Ask before

Deleting channels, videos or recordings, regenerating stream or signing keys (breaks running streams and existing links),
or changing a channel's security settings.
