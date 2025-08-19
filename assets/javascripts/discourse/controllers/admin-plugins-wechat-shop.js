import Controller from "@ember/controller";
import { action } from "@ember/object";
import { tracked } from "@glimmer/tracking";
import DiscourseURL from "discourse/lib/url";
import { ajax } from "discourse/lib/ajax";

export default class AdminPluginsWechatShopController extends Controller {
  @tracked mode = "native";
  @tracked amountFen = 1;
  @tracked description = "Test order from Admin UI";
  @tracked result = null;

  @action
  async createOrder() {
    this.result = null;
    try {
      const resp = await ajax("/wechat-shop/create", {
        type: "POST",
        data: {
          mode: this.mode,
          total: this.amountFen,
          description: this.description,
        },
      });
      this.result = resp;
    } catch (e) {
      this.result = { success: false, error: e?.jqXHR?.responseJSON || e.toString() };
    }
  }

  @action
  openH5() {
    const url = this.result?.data?.h5_url;
    if (url) {
      window.open(url, "_blank");
    }
  }
}
