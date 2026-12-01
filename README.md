# director-cloud

The director in a cloud Claude session.

The whole director (projects, generations, cuts, renders) in a cloud Claude session, with no computer: you talk to Claude in the Claude app and watch the pages on your phone through Tailscale. Projects and footage live on Google Drive.

- `setup.sh`: the cloud environment's setup script. It installs the program, ComfyUI (CPU torch: the paid models run at the partners), ffmpeg, rclone and Tailscale under `/opt/reminiscor`. The cloud keeps the result for about a week when the script ends within about 5 minutes.
- This repo is what the sessions open. Its hooks (`.claude/settings.json`) pull from Drive and start the director and Tailscale (`bin/session-start`), and push to Drive at the end of each turn (`bin/drive push`). `CLAUDE.md` tells the cloud Claude how to work here.
- `setup.sh` is only for this environment, not for developing the program.
- If the setup script ever runs past 5 minutes, the program's `setup --montage-only` (no ComfyUI, so no generations) is the fallback.

## Drive

```
Reminiscor/
  inbox/   your footage: put clips here, the session finds them in ./inbox
  films/   films the session saved (project renders <p> rN --save films)
  data/    the director's records and media (director.db, eula.txt, media/, outputs/, projects/, themes/)
```

Nothing is deleted on either side. `director.db` is one file: `push` refuses when another machine pushed since this one pulled. The Mac can share the same projects with `bin/drive push` and `pull` (app stopped for a pull).

## Set up once

1. **GitHub.** This repo, connected to Claude Code on the web (claude.ai/code).
2. **Google Drive.** On the Mac: `brew install rclone`, then `rclone authorize drive`; it opens the browser and prints a JSON token. A folder `Reminiscor` on Drive with `inbox/` in it.
3. **Tailscale.** An account at tailscale.com, the Tailscale app on the phone signed in to it, and an auth key: admin console → Settings → Keys → Generate auth key, **Reusable** and **Ephemeral** on.
4. **Comfy API key** for paid generations: platform.comfy.org/profile/api-keys.
5. **The plugin.** claude.ai/customize/plugins: add the marketplace `reminiscor-vr/skills` and the reminiscor-director plugin (the cloud does not take plugins from the repo).
6. **The cloud environment** for that repo (claude.ai/code → environment settings):
   - Setup script: the whole of `setup.sh`.
   - Network access: **Full** (Tailscale and Drive need hosts outside the default list).
   - Environment variables (anyone who uses this environment can read them: keep it yours):
     ```
     RCLONE_CONFIG_GDRIVE_TOKEN=<the JSON from step 2, on one line>
     TS_AUTHKEY=<the key from step 3>
     COMFY_API_KEY=<the key from step 4>
     ```
7. **First session.** Open a session on the repo and say "start the director". The first time, the program asks you to accept its licence (only with a written agreement with Reminiscor); Drive keeps `eula.txt` for the next sessions. The start prints the address, `http://reminiscor-cloud.<your tailnet>.ts.net/projects`: open it on the phone with Tailscale on.
