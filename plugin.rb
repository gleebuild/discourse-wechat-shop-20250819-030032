# frozen_string_literal: true
# name: discourse-wechat-shop-20250819-030032
# about: Minimal WeChat Pay v3 (Native/H5) integration with an admin test UI
# version: 0.1.0
# authors: ChatGPT
# url: https://meta.discourse.org/t/controllers-and-routes/376468
# required_version: 3.0.0

enabled_site_setting :wechat_shop_enabled

# Depend on a Ruby gem for WeChat Pay v3 helper methods (signing, verify, decrypt)
# This will be installed on rebuild.
gem 'wechatpay-api', '~> 0.2.1'

register_asset 'stylesheets/wechat-shop.scss', :admin

add_admin_route 'wechat_shop.title', 'wechat-shop'
Discourse::Application.routes.append do
  get '/admin/plugins/wechat-shop' => 'admin/plugins#index', constraints: AdminConstraint.new
end

after_initialize do
  module ::WechatShop
    PLUGIN_NAME = "discourse-wechat-shop-20250819-030032"
  end

  require_relative 'lib/wechat_shop/engine'
  require_relative 'app/controllers/wechat_shop/pay_controller'
end
