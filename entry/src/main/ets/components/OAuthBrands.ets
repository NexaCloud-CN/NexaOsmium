/**
 * Third-party OAuth brand marks. The SVG assets live in resources/base/media
 * and mirror the Android client's icon set.
 */
@Component
export struct OAuthBrandIcon {
  @Prop provider: string = 'google';
  @Prop iconSize: number = 22;
  @Prop white: boolean = false;

  private iconResource(): Resource {
    const key = this.provider.trim().toLowerCase();
    if (key === 'wechat') {
      return this.white ? $r('app.media.ic_oauth_wechat_white') : $r('app.media.ic_oauth_wechat');
    }
    if (key === 'qq') {
      return $r('app.media.ic_oauth_qq');
    }
    return $r('app.media.ic_oauth_google');
  }

  build() {
    Image(this.iconResource())
      .width(this.iconSize)
      .height(this.iconSize)
      .objectFit(ImageFit.Contain)
      .draggable(false)
  }
}
