require 'rails_helper'

RSpec.describe Channel::Email, type: :model do
  around do |example|
    original_push_mode = ENV['GMAIL_PUSH_MODE']
    original_project_id = ENV['GCP_PROJECT_ID']
    example.run
  ensure
    ENV['GMAIL_PUSH_MODE'] = original_push_mode
    ENV['GCP_PROJECT_ID'] = original_project_id
  end

  describe '#use_push_notifications?' do
    it 'does not use Gmail push when no watch history is present' do
      channel = described_class.new(
        email: 'agent@gmail.com',
        provider: 'google',
        provider_config: { 'push_enabled' => true }
      )

      expect(channel.use_push_notifications?).to be(false)
    end

    it 'uses Gmail push only when Pub/Sub is configured and a watch exists' do
      ENV['GCP_PROJECT_ID'] = 'hyvelox-prod'
      ENV['GMAIL_PUSH_MODE'] = 'enabled'
      channel = described_class.new(
        email: 'agent@gmail.com',
        provider: 'google',
        provider_config: { 'push_enabled' => true, 'watch_history_id' => '12345' }
      )

      expect(channel.use_push_notifications?).to be(true)
    end
  end

  describe '#enable_push!' do
    it 'falls back to Gmail OAuth IMAP polling when Pub/Sub is not configured' do
      ENV.delete('GCP_PROJECT_ID')
      ENV['GMAIL_PUSH_MODE'] = 'enabled'
      channel = described_class.create!(
        email: 'agent@gmail.com',
        provider: 'google',
        provider_config: { 'refresh_token' => 'refresh-token', 'push_enabled' => true, 'watch_history_id' => 'stale' }
      )

      expect(channel.enable_push!).to be(false)

      channel.reload
      expect(channel.provider_config['push_enabled']).to be(false)
      expect(channel.provider_config).not_to have_key('watch_history_id')
      expect(channel.imap_enabled).to be(true)
      expect(channel.imap_address).to eq('imap.gmail.com')
      expect(channel.imap_port).to eq(993)
      expect(channel.imap_login).to eq('agent@gmail.com')
    end
  end
end
