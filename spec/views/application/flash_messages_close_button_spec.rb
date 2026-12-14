RSpec.describe "application/_flash_messages", type: :view do
  it "gives the button that closes a message a name" do
    flash[:notice] = "Saved"

    render

    button = Nokogiri::HTML(rendered).at_css("button.btn-close")
    expect(button["aria-label"]).to eq(I18n.t("global.close"))
  end
end
