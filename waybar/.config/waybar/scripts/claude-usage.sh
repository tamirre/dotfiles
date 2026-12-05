#!/usr/bin/env bash
# Waybar module: Claude subscription usage.
# Reads the OAuth token Claude Code already stores locally at runtime,
# so no key ever lives in the waybar config.
CREDS="$HOME/.claude/.credentials.json"
token=$(jq -r '.claudeAiOauth.accessToken // empty' "$CREDS" 2>/dev/null)
if [[ -z $token ]]; then
  echo '{"text":"󰚩 --","tooltip":"No Claude Code login found","class":"error"}'; exit 0
fi

resp=$(curl -sf --max-time 10 https://api.anthropic.com/api/oauth/usage \
  -H "Authorization: Bearer $token" \
  -H "anthropic-beta: oauth-2025-04-20") || {
  echo '{"text":"󰚩 ?","tooltip":"Usage request failed (token expired? run claude once)","class":"error"}'; exit 0
}

jq -c '
  def pct: (. // 0 | floor);
  def bar: (. / 10 | round) as $n |
    [range(0;10)] | map(
      (if . < $n then 3 else 0 end) + (if . == 0 then 0 elif . == 9 then 2 else 1 end)
      | [60928 + .] | implode) | join("")
    | "<span font_family=\"SauceCodePro Nerd Font Mono\" size=\"small\" rise=\"1pt\">\(.)</span>";
  def when: if . then (sub("\\.[0-9]+"; "") | sub("\\+00:00$"; "Z") | fromdateiso8601 | strflocaltime("%a %H:%M")) else "-" end;
  (.five_hour.utilization | pct) as $s |
  (.seven_day.utilization | pct) as $w |
  {
    text: "󰚩 \($s | bar) \($s)%  W \($w)%",
    percentage: $s,
    tooltip: "5h session: \($s)% (resets \(.five_hour.resets_at | when))\nWeekly:     \($w)% (resets \(.seven_day.resets_at | when))",
    class: (if $s >= 90 then "critical" elif $s >= 70 then "warning" else "normal" end)
  }' <<<"$resp"
