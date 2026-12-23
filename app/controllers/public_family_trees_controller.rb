class PublicFamilyTreesController < ApplicationController
  skip_before_action :authenticate_user!, raise: false
  rate_limit to: 60, within: 1.minute, only: :show
  layout "public_tree"
  before_action :lock_down_headers

  def show
    family = Family.find_by(public_share_token: params[:token].to_s)
    return head(:not_found) unless family&.public_share_active?

    @family = family
    root = User.find_by(id: family.public_share_root_id)
    @family_tree = root && FamilyTreeBuilder.new(family).build(root)
  end

  private

  def lock_down_headers
    response.headers["X-Robots-Tag"]    = "noindex, nofollow"
    response.headers["Referrer-Policy"] = "no-referrer"
    response.headers["Cache-Control"]   = "private, no-store"  # so revoking works immediately
  end
end
