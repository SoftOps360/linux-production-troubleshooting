#!/usr/bin/env bash
# Ep4 / demo 3 - break nginx's config on purpose, find the exact error, restore.  LAB USE ONLY.
[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"   # started with "sh"? re-run with bash
# docker exec labsystemd bash /lab/ep4/03_broken_config.sh
systemctl start nginx; sleep 1
echo "### healthy:"; systemctl is-active nginx; curl -s -o /dev/null -w "HTTP %{http_code}\n" http://localhost/
cp /etc/nginx/nginx.conf /tmp/nginx.conf.good                    # ALWAYS keep a good copy before editing
sed -i 's/^http {/http {\n    invalid_directive on;/' /etc/nginx/nginx.conf
echo; echo "### 1) restart with the broken config"
systemctl restart nginx; echo "restart exit code: $?"
echo; echo "### 2) status:"
systemctl status nginx --no-pager | head -12
echo; echo "### 3) the journal says WHY:"
journalctl -u nginx -n 8 --no-pager -o cat
echo; echo "### 4) test the config WITHOUT touching the service  (exact file + line number):"
nginx -t 2>&1
echo; echo "### 5) restore the good config, test, restart"
cp /tmp/nginx.conf.good /etc/nginx/nginx.conf
nginx -t 2>&1 | tail -1
systemctl restart nginx; systemctl is-active nginx; curl -s -o /dev/null -w "HTTP %{http_code}\n" http://localhost/
echo; echo "### BONUS - a missing environment file (a common 'works on my machine' failure)"
cat > /etc/systemd/system/envdemo.service <<'U'
[Service]
EnvironmentFile=/etc/envdemo/app.env
ExecStart=/bin/sleep 300
U
systemctl daemon-reload; systemctl start envdemo 2>&1 | head -2
systemctl status envdemo --no-pager | grep -E 'Active:|Process:'
journalctl -u envdemo -n 3 --no-pager -o cat
rm -f /etc/systemd/system/envdemo.service; systemctl daemon-reload; systemctl reset-failed envdemo 2>/dev/null; systemctl stop nginx
