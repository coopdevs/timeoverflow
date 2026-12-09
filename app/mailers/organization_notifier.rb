class OrganizationNotifier < ActionMailer::Base
  default from: "\"TimeOverflow\" <info@timeoverflow.org>"

  def recent_posts(posts, locale, users)
    @offers = posts.where(type: "Offer").take(10)
    @inquiries = posts.where(type: "Inquiry").take(10)
    @organization_name = posts.take.organization.name

    I18n.with_locale(locale) do
      mail(bcc: users.map(&:email))
    end
  end

  def new_petition(petition)
    @user = petition.user
    organization = petition.organization
    org_managers = organization.all_managers
    @organization_name = organization.name

    I18n.with_locale(org_managers.first&.locale) do
      mail(
        subject: default_i18n_subject(organization_name: organization.name),
        bcc: org_managers.pluck(:email).uniq
      )
    end
  end

  def petition_sent(petition)
    @organization_name = petition.organization.name

    I18n.with_locale(petition.user.locale) do
      mail(
        subject: default_i18n_subject(organization_name: @organization_name),
        to: petition.user.email
      )
    end
  end

  def member_deleted(username, organization)
    @username = username
    org_managers = organization.all_managers

    I18n.with_locale(org_managers.first&.locale) do
      mail(
        subject: default_i18n_subject(organization_name: organization.name),
        bcc: org_managers.pluck(:email).uniq
      )
    end
  end

  def no_membership_warning(user)
    I18n.with_locale(user.locale) do
      mail(
        subject: default_i18n_subject,
        to: user.email
      )
    end
  end
end
