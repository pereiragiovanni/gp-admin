module AvatarHelper
  AVATAR_COLORS = %w[
    #ef4444 #f97316 #f59e0b #84cc16 #22c55e
    #14b8a6 #06b6d4 #3b82f6 #6366f1 #a855f7
    #ec4899 #f43f5e
  ].freeze

  # URL usável em qualquer <img src="...">: o attachment real, ou um SVG gerado
  # com a inicial do nome sobre uma cor consistente por usuário (estilo Gmail).
  def avatar_src(user)
    return url_for(user.avatar) if user.avatar.attached?

    initial = (user.name.presence || user.email_address).first.upcase
    color = AVATAR_COLORS[Digest::MD5.hexdigest(user.email_address).to_i(16) % AVATAR_COLORS.size]

    svg = <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">
        <rect width="100" height="100" fill="#{color}" />
        <text x="50" y="50" font-family="sans-serif" font-size="42" fill="#fff"
              text-anchor="middle" dominant-baseline="central" font-weight="600">#{initial}</text>
      </svg>
    SVG

    "data:image/svg+xml,#{ERB::Util.url_encode(svg)}"
  end
end
