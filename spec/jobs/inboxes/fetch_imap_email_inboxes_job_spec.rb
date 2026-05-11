require 'rails_helper'

RSpec.describe Inboxes::FetchImapEmailInboxesJob, type: :job do
  describe '#perform' do
    it 'schedules OAuth IMAP polling for Gmail channels when push is not usable' do
      channel = Channel::Email.create!(
        email: 'agent@gmail.com',
        provider: 'google',
        provider_config: { 'refresh_token' => 'refresh-token', 'push_enabled' => true }
      )
      Inbox.create!(channel: channel, name: 'Gmail Inbox')

      expect(Inboxes::FetchImapEmailsJob).to receive(:perform_later).with(channel)

      described_class.new.perform
    end
  end
end
