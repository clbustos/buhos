require_relative 'spec_helper'

describe 'Review technical record' do
  include RSpecMixin

  before do
    configure_empty_database
    @review=SystematicReview.create(name: 'Shared review', group_id: 1, sr_administrator: 1, stage: 'search', active: true)
    @other_review=SystematicReview.create(name: 'Other review', group_id: 2, sr_administrator: 1, stage: 'search', active: true)
  end

  %w[guest analyst review_collaborator independent_researcher].each do |role|
    it "lets a #{role} open the technical record from the review list" do
      user=User.create(login: 'reader', name: 'Reader', email: 'reader@example.com',
                       password: Digest::SHA1.hexdigest('secret'), role_id: role)
      @review.group.add_user(user)
      post '/login', user: user.login, password: 'secret'

      get '/reviews', {}, 'SCRIPT_NAME'=>'/buhos'
      expect(last_response).to be_ok
      path="/review/#{@review.id}"
      expect(Nokogiri::HTML(last_response.body).at_css("a[href='/buhos#{path}']").text).to eq(I18n.t(:View_technical_record))

      get path, {}, 'SCRIPT_NAME'=>'/buhos'
      expect(last_response).to be_ok
      expect(last_response.body).to include(@review.name)
    end
  end

  it 'denies a collaborator access to the technical record of another group' do
    user=User.create(login: 'reader', name: 'Reader', email: 'reader@example.com',
                     password: Digest::SHA1.hexdigest('secret'), role_id: 'review_collaborator')
    @review.group.add_user(user)
    post '/login', user: user.login, password: 'secret'

    get "/review/#{@other_review.id}"
    expect(last_response.status).to eq(403)
  end

end
