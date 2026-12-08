# watch-it-evolve-render

Render machinery only. No project files live here.

- **Input:** a sealed ticket (RSA-OAEP + AES-256). Only this repo's `ENGINE_PRIVATE_KEY` secret can open it, and every value is masked in the logs.
- **Project files:** pulled at render time from a private repo with a read-only deploy key (`CONTENT_SSH_KEY` secret).
- **Machines:** up to 19 picture machines plus 1 sound machine run at once. Each machine locks its piece with `CHUNK_KEY` before uploading it.
- **Output:** `locked-<run id>` holds `video.bin` (AES-256 with a one-time key), `key.bin` (that key, locked with `video_public.pem`) and a checksum. The private half of that key is not on GitHub.
- **Burn:** pieces are deleted as soon as the join finishes. Final videos are burned right after posting (`Burn` workflow with the run id), and anything left is burned after 24 hours (hourly `Burn` sweep, plus 1-day artifact retention).
