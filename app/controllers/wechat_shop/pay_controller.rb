# frozen_string_literal: true
require 'securerandom'

module WechatShop
  class PayController < ::ApplicationController
    requires_plugin WechatShop::PLUGIN_NAME
    skip_before_action :verify_authenticity_token, only: [:notify]

    def client
      raise Discourse::InvalidAccess.new unless SiteSetting.wechat_shop_enabled
      @client ||= ::Wechatpay::Api.client do |klass|
        klass.new(
          SiteSetting.wechat_shop_appid,
          SiteSetting.wechat_shop_mchid,
          key:     SiteSetting.wechat_shop_apiv3_key,
          cert:    SiteSetting.wechat_shop_private_key_pem,
          cert_no: SiteSetting.wechat_shop_serial_no
        )
      end
    end

    def create
      mode         = (params[:mode] || 'native').to_s
      out_trade_no = params[:out_trade_no].presence || "disc#{Time.now.to_i}#{SecureRandom.hex(4)}"
      total        = params[:total].to_i
      description  = params[:description].presence || 'Discourse Order'
      if total <= 0
        return render_json_error('param total (amount in fen) required and > 0', status: 422)
      end

      notify_url = SiteSetting.wechat_shop_notify_url.presence || "#{Discourse.base_url}/wechat-shop/notify"

      body = {
        appid:        SiteSetting.wechat_shop_appid,
        mchid:        SiteSetting.wechat_shop_mchid,
        description:  description,
        out_trade_no: out_trade_no,
        notify_url:   notify_url,
        amount:       { total: total, currency: 'CNY' },
      }

      case mode
      when 'native'
        resp = client.post('/v3/pay/transactions/native', body)
        render_json_dump({ success: true, mode: 'native', data: resp })
      when 'h5'
        body[:scene_info] = {
          payer_client_ip: request.remote_ip,
          h5_info: { type: 'Wap', app_name: SiteSetting.title, app_url: Discourse.base_url }
        }
        resp = client.post('/v3/pay/transactions/h5', body)
        render_json_dump({ success: true, mode: 'h5', data: resp })
      else
        render_json_error('unsupported mode: use native or h5', status: 400)
      end
    rescue => e
      Rails.logger.error("[wechat-shop] create error: #{e.class} #{e.message}\n#{e.backtrace&.first(5)&.join("\n")}" )
      render_json_error e.message
    end

    # WeChat Pay payment result callback
    def notify
      raw = request.raw_post
      headers = {}
      request.headers.each do |k, v|
        headers[k] = v if k.start_with?('HTTP_') || %w[Wechatpay-Signature Wechatpay-Timestamp Wechatpay-Nonce Wechatpay-Serial].include?(k)
      end
      decrypted = client.notice(headers, raw) # verify signature + decrypt resource using apiv3 key
      Rails.logger.info("[wechat-shop] notify decrypted: \#{decrypted.inspect}")
      render plain: 'success', status: 200
    rescue => e
      Rails.logger.error("[wechat-shop] notify error: #{e.class} #{e.message}")
      render plain: 'fail', status: 500
    end
  end
end
