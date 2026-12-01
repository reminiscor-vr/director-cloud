# Director workspace

A cloud Claude session running the reminiscor-director program, as on the creator's computer: projects, generations, cuts and renders, with the reminiscor-director skill (the plugin, added to the claude.ai account). The creator watches the pages on their phone through Tailscale. This repo holds no media and no records: they live on Google Drive.

- The environment's setup script (`cloud/setup.sh` of seedance_director) installed the program, ComfyUI, ffmpeg, rclone and Tailscale under `/opt/reminiscor`. The session start (`bin/session-start`) pulled the projects from Drive, the creator's footage from Drive's `inbox/` into `./inbox/`, started the director and put its pages on the tailnet; its output above says the address.
- **Links.** The pages are not on this machine's 127.0.0.1 for the creator: in every page link, put the Tailscale address from the session start in place of `http://127.0.0.1:8765`. Never open the pages in a browser here; the creator opens them on the phone.
- Footage comes in with `project add` or `project cut` from `./inbox/…`. Never commit `inbox/`, `films/` or anything from the data folder.
- Each turn's end pushes the projects to Drive (`bin/drive push`). After a render the creator wants as a file, save it with `project renders <p> rN --save films` and push: it lands in Drive's `Reminiscor/films/`.
- If `bin/drive push` says Drive's records changed since the pull, another machine (the Mac) pushed: tell the creator, and push `--force` only on their word.
- Paid generations need `COMFY_API_KEY` in the cloud environment; the Run card and `--priced` rules of the skill hold here as everywhere.
