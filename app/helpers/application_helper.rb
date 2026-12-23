module ApplicationHelper
    def share_family
  return @share_family if defined?(@share_family)

  family = current_user.families.find_by(id: params[:family_id]) if params[:family_id].present?
  family ||= @active_family || current_user.families.first

  # same "friend" check as DashboardController
  @share_family = (family if family && family.family_memberships.last&.membership_type != "friend")
end
end
