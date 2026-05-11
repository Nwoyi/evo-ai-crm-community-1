class Imap::GoogleFetchEmailService < Imap::BaseFetchEmailService
  def fetch_emails
    return if channel.provider_config.to_h['refresh_token'].blank?

    fetch_mail_for_channel
  end

  private

  def authentication_type
    'XOAUTH2'
  end

  def imap_password
    Google::RefreshOauthTokenService.new(channel: channel).access_token
  end

  def build_imap_client
    imap = Net::IMAP.new(channel.imap_address.presence || 'imap.gmail.com', port: channel.imap_port.presence || 993, ssl: true)
    imap.authenticate(authentication_type, channel.imap_login.presence || channel.email, imap_password)
    imap.select('INBOX')
    imap
  end
end
