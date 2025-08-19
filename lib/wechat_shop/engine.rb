# frozen_string_literal: true
module WechatShop
  class Engine < ::Rails::Engine
    engine_name 'wechat_shop'
    isolate_namespace WechatShop
  end
end

WechatShop::Engine.routes.draw do
  post '/create' => 'pay#create'
  post '/notify' => 'pay#notify'
end

Discourse::Application.routes.append do
  mount ::WechatShop::Engine, at: '/wechat-shop'
end
