RSpec.describe TransfersHelper do
  describe 'accounts_from_movements' do
    let(:organization) { Fabricate(:organization) }
    let(:member) { Fabricate(:member, organization: organization) }
    let(:transfer) { Fabricate(:transfer, source: organization.account, destination: member.account) }

    it 'return accounts entries' do
      expect(helper.accounts_from_movements(transfer)).to eq([
        organization.to_s,
        member.display_name_with_uid
      ])
    end

    it 'return accounts entries with links' do
      expect(helper.accounts_from_movements(transfer, with_links: true)).to include(/<a href=.*<\/a>/)
    end

    context 'with names containing HTML special characters' do
      let(:organization) { Fabricate(:organization, name: "Bread & <Roses>") }
      let(:member) do
        Fabricate(:member, organization: organization,
                           user: Fabricate(:user, username: "Miles O'Brien"))
      end

      it 'returns plain text names without links' do
        expect(helper.accounts_from_movements(transfer)).to eq([
          "Bread & <Roses>",
          "Miles O'Brien (#{member.member_uid})"
        ])
      end

      it 'escapes the names in links' do
        links = helper.accounts_from_movements(transfer, with_links: true)

        expect(links.first).to include(">Bread &amp; &lt;Roses&gt;</a>")
        expect(links.last).to include(">Miles O&#39;Brien (#{member.member_uid})</a>")
      end
    end
  end
end
