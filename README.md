# discourse-wechat-shop-20250819-030032

A minimal Discourse plugin that exposes two backend endpoints using WeChat Pay API v3:

- `POST /wechat-shop/create` — creates an order in **Native** (PC扫码) or **H5** mode.
- `POST /wechat-shop/notify` — receives WeChat Pay callback; verifies signature & decrypts payload.

It also adds an Admin test page at **/admin/plugins/wechat-shop**.

## Install

1. Copy this folder into your Discourse `plugins/` directory (host or inside the container).
2. Rebuild Discourse (on host):

   ```bash
   cd /var/discourse
   ./launcher rebuild app
   ```

3. Go to **Admin → Settings → Plugins**: search `wechat_shop_*` and fill:
   - `wechat_shop_enabled = true`
   - `wechat_shop_appid`
   - `wechat_shop_mchid`
   - `wechat_shop_serial_no`
   - `wechat_shop_apiv3_key`
   - `wechat_shop_private_key_pem` (paste full PEM text, including headers)
   - `wechat_shop_notify_url` (optional)

4. Visit **/admin/plugins/wechat-shop** to create a test order.

## API Quick Test

```bash
# Native (PC扫码) create order, amount 1 fen
curl -X POST https://YOUR_FORUM/wechat-shop/create \
  -H 'Content-Type: application/json' \
  -d '{"mode":"native","total":1,"description":"Test"}'
```

Returns JSON including `data.code_url` for QR.

## Notes

- **H5** requires `scene_info` with `h5_info` and client real IP; this plugin fills defaults.
- WeChat has **no test sandbox** — use small amounts and cancel at confirmation, or limit to specific operator accounts.
- For production, persist orders to DB and reconcile in `notify` handler; this plugin logs the decrypted payload only.
