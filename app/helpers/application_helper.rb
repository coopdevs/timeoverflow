module ApplicationHelper
  TEXT_SUCCESS = 'text-success'.freeze
  TEXT_DANGER = 'text-danger'.freeze

  def page_title
    current_organization || 'TimeOverflow'
  end

  # Users without an uploaded picture get a Gravatar image by default.
  # With DEFAULT_AVATAR=initials the picture is generated locally from the
  # user's initials instead, so no e-mail hash is sent to gravatar.com.
  def avatar_url(user, size = 32)
    return user.avatar.variant(resize_to_fit: [size, size]) if user.avatar.attached?

    if ENV.fetch("DEFAULT_AVATAR", "gravatar") == "initials"
      initials_avatar_url(user, size)
    else
      gravatar_url(user, size)
    end
  end

  def initials_avatar_url(user, size = 32)
    name = user.username.to_s
    initials = name.scan(/[\p{L}\p{N}]+/).first(2).map { |word| word[0] }.join.upcase
    initials = "?" if initials.empty?
    hue = Digest::MD5.hexdigest(name).to_i(16) % 360

    svg = <<~SVG.squish
      <svg xmlns="http://www.w3.org/2000/svg" width="#{size}" height="#{size}" viewBox="0 0 100 100">
      <rect width="100" height="100" fill="hsl(#{hue}, 45%, 30%)"/>
      <text x="50" y="50" dy="0.35em" text-anchor="middle" fill="#fff"
      font-family="sans-serif" font-size="42" font-weight="600">#{initials}</text>
      </svg>
    SVG

    "data:image/svg+xml;charset=utf-8,#{ERB::Util.url_encode(svg)}"
  end

  def gravatar_url(user, size = 32)
    gravatar_id = Digest::MD5.hexdigest(user.email).downcase
    gravatar_options = {
      set: "set1",
      gravatar: "hashed",
      size: "#{size}x#{size}",
      d: "identicon"
    }

    "https://www.gravatar.com/avatar/#{gravatar_id}.png?#{gravatar_options.to_param}"
  end

  def organization_logo
    org = @organization || @current_organization

    return unless org && org.logo.attached? && org.errors.details[:logo].blank?
    return if "#{controller_name}##{action_name}".in? %w(organizations#index pages#show)

    content_tag(:div, class: "row organization-logo") do
      image_tag org.logo.variant(resize_to_fit: [200, nil])
    end
  end

  def mdash
    raw "&mdash;"
  end

  def seconds_to_hm(seconds, default = mdash)
    sign = seconds <=> 0

    if sign.try :nonzero?
      minutes, _seconds = seconds.abs.divmod(60)
      hours, minutes = minutes.divmod(60)
      format("%s%d:%02d", ("-" if sign < 0), hours, minutes)
    else
      default
    end
  end

  # Footer links: an address set in the environment, otherwise a document
  # with the label "help" or "privacy" added in the admin panel.
  def help_url
    ENV["HELP_URL"].presence || document_path_for("help") || "https://adbdt.org/contacta/"
  end

  def privacy_policy_url
    ENV["PRIVACY_POLICY_URL"].presence || document_path_for("privacy")
  end

  def document_path_for(label)
    document = Document.find_by(label: label, documentable_id: nil)
    document_path(document) if document
  end

  def tnc_path
    document_path(Document.terms_and_conditions || 0, modal: true)
  end

  def show_error_messages!(resource)
    return "" if resource.errors.empty?

    messages = resource.errors.
               full_messages.map { |msg| content_tag(:li, msg) }.join
    html = <<-HTML
    <div class="alert alert-danger d-flex justify-content-between">
      <ul>
        #{messages}
      </ul>
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
    HTML

    html.html_safe
  end

  # Use as <%= markdown content %> or <%= m content %>
  # Content can be nil, in that case
  # it will be the same as an empty string.
  def markdown(content)
    RDiscount.new(content || ''.freeze).to_html.html_safe
  end
  alias m markdown

  # Green or red CSS class depending on whether
  # positive or negative amount
  def green_red(amount)
    case amount <=> 0
    when -1 then TEXT_DANGER
    when 0 then nil
    when 1 then TEXT_SUCCESS
    end
  end

  def get_body_css_class(controller)
    classes = {
      'home' => 'landing-page',
      'sessions' => 'login-page',
      'pages' => 'pages',
      'unlocks' => 'unlocks-page',
      'passwords' => 'passwords-page',
      'confirmations' => 'confirmations-page'
    }

    "#{classes[controller]}"
  end

  def alert_class(alert)
    case alert
    when 'error', 'alert'
      'alert-danger'
    when 'notice'
      'alert-success'
    else
      'alert-info'
    end
  end

  def show_no_membership_warning?
    current_user&.no_membership_warning? && !devise_controller?
  end
end
