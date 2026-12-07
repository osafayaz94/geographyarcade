#!/bin/sh
# Runs on the Hostinger server (copied to ~/social-daily/run.sh by .github/workflows/social-daily.yml).
# A server cron job runs `sh ~/social-daily/run.sh` at 14:00 and 16:00 UTC (19:00 and 21:00 in
# Pakistan) to post the day's approved Geography Arcade post. `run.sh check` only tests the logins.
D="$HOME/social-daily"
NODE=/opt/alt/alt-nodejs24/root/usr/bin/node
cd "$D/app" || exit 1
umask 077
cat "$D/fb.env" "$D/ig.env" > "$D/social.env"
echo "==== $(date -u '+%Y-%m-%d %H:%M UTC') ${1:-post}" >> "$D/log.txt"
SOCIAL_ENV="$D/social.env" SOCIAL_STATE="$D/state" "$NODE" scripts/social-daily.mjs "${1:-post}" >> "$D/log.txt" 2>&1
# Keep the Instagram login the poster may have renewed.
grep -E '^IG_(ACCESS_TOKEN|TOKEN_REFRESHED)=' "$D/social.env" > "$D/ig.env.new" && [ -s "$D/ig.env.new" ] && mv "$D/ig.env.new" "$D/ig.env"
rm -f "$D/social.env" "$D/ig.env.new"
# Keep the log short: the last 400 lines.
tail -n 400 "$D/log.txt" > "$D/log.tmp" && mv "$D/log.tmp" "$D/log.txt"
