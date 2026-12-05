require 'rails_helper'

RSpec.describe ActiveAdmin::ResourceController, type: :request do
  include Rails.application.routes.url_helpers

  let(:application) { ActiveAdmin::Application.new }
  let(:namespace) { application.namespace(:root) { |n| n.site_title = nil } }
  let(:page) { Capybara.string(response.body) }

  let(:resource) do
    namespace.register Post do
      permit_params :title, :body
      config.create_another = true
    end
  end

  # JSON requests set an Accept header rather than a .json suffix: the test app
  # raises on unpermitted parameters and a path suffix adds a `format` parameter.
  let(:json) { { 'Accept' => 'application/json' } }

  around do |example|
    with_temp_application(application) do
      load_resources do
        namespace.register User
        resource
      end
      example.call
    end
    namespace.unload!
  end

  describe 'CRUD actions' do
    let!(:post_record) { Post.create!(title: 'Hello', body: 'World') }

    it 'renders index' do
      get '/posts'
      expect(response).to have_http_status(:ok)
      expect(page).to have_css 'td.col-title', text: 'Hello'
    end

    it 'renders index as JSON' do
      get '/posts.json'
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.map { |p| p['title'] }).to eq ['Hello']
    end

    it 'streams index as CSV named after the collection' do
      get '/posts.csv'
      expect(response).to have_http_status(:ok)
      expect(response.headers['Content-Disposition']).to include "posts-#{Time.zone.now.to_date}.csv"
      expect(response.body).to include 'Hello'
    end

    it 'renders show' do
      get "/posts/#{post_record.id}"
      expect(response).to have_http_status(:ok)
      expect(page).to have_content 'Hello'
    end

    it 'renders show as JSON' do
      get "/posts/#{post_record.id}.json"
      expect(response.parsed_body['title']).to eq 'Hello'
    end

    it 'renders new' do
      get '/posts/new'
      expect(response).to have_http_status(:ok)
      expect(page).to have_css 'form#new_post'
    end

    it 'renders edit' do
      get "/posts/#{post_record.id}/edit"
      expect(response).to have_http_status(:ok)
      expect(page).to have_css "form#edit_post"
    end

    it 'creates, redirecting to the new resource with a flash notice' do
      expect { post '/posts', params: { post: { title: 'New' } } }.to change(Post, :count).by(1)
      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to "/posts/#{Post.last.id}"
      expect(flash[:notice]).to eq 'Post was successfully created.'
    end

    it 'creates via JSON' do
      post '/posts', params: { post: { title: 'New' } }, headers: json
      expect(response).to have_http_status(:created)
      expect(response.parsed_body['title']).to eq 'New'
    end

    it 'creates another, redirecting to new' do
      post '/posts', params: { post: { title: 'New' }, create_another: 'on' }
      expect(response).to redirect_to '/posts/new?create_another=on'
    end

    it 'updates, redirecting to the resource with a flash notice' do
      patch "/posts/#{post_record.id}", params: { post: { title: 'Changed' } }
      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to "/posts/#{post_record.id}"
      expect(flash[:notice]).to eq 'Post was successfully updated.'
      expect(post_record.reload.title).to eq 'Changed'
    end

    it 'updates via JSON' do
      patch "/posts/#{post_record.id}", params: { post: { title: 'Changed' } }, headers: json
      expect(response).to have_http_status(:no_content)
    end

    it 'destroys, redirecting to the collection with a flash notice' do
      expect { delete "/posts/#{post_record.id}" }.to change(Post, :count).by(-1)
      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to '/posts'
      expect(flash[:notice]).to eq 'Post was successfully destroyed.'
    end

    it 'destroys via JSON' do
      delete "/posts/#{post_record.id}", headers: json
      expect(response).to have_http_status(:no_content)
    end
  end

  describe 'failed saves' do
    let(:resource) do
      namespace.register Post do
        permit_params :title

        controller do
          def save_resource(object)
            object.errors.add(:title, 'is not acceptable')
            false
          end
        end
      end
    end

    let!(:post_record) { Post.create!(title: 'Hello') }

    it 're-renders new as unprocessable on failed create' do
      expect { post '/posts', params: { post: { title: 'New' } } }.not_to change(Post, :count)
      expect(response).to have_http_status(:unprocessable_entity)
      expect(page).to have_css 'form#new_post'
      expect(page).to have_content 'is not acceptable'
    end

    it 're-renders edit as unprocessable on failed update' do
      patch "/posts/#{post_record.id}", params: { post: { title: 'Changed' } }
      expect(response).to have_http_status(:unprocessable_entity)
      expect(page).to have_css "form#edit_post"
    end

    it 'returns errors as JSON on failed create' do
      post '/posts', params: { post: { title: 'New' } }, headers: json
      expect(response).to have_http_status(:unprocessable_entity)
      expect(response.parsed_body).to eq('errors' => { 'title' => ['is not acceptable'] })
    end
  end

  describe 'actions' do
    let(:resource) do
      namespace.register Post do
        actions :index, :show
      end
    end

    let!(:post_record) { Post.create!(title: 'Hello') }

    it 'serves the listed actions' do
      get "/posts/#{post_record.id}"
      expect(response).to have_http_status(:ok)
    end

    it 'does not route unlisted actions' do
      expect(PostsController.action_methods).not_to include('new', 'create', 'edit', 'update', 'destroy')
      get '/posts/new' # matches show with id "new"
      expect(response).to have_http_status(:not_found)
    end

    context 'with all except some' do
      let(:resource) do
        namespace.register Post do
          actions :all, except: [:destroy, :edit]
        end
      end

      it 'removes the excepted actions' do
        expect(PostsController.action_methods).to include('index', 'show', 'new', 'create', 'update')
        expect(PostsController.action_methods).not_to include('destroy', 'edit')
      end
    end
  end

  describe 'customized responses' do
    let(:resource) do
      namespace.register Post do
        permit_params :title

        controller do
          def create
            create! { collection_path(created: 1) }
          end

          def update
            update! do |format|
              format.html { redirect_to collection_path(updated: 1) }
            end
          end
        end
      end
    end

    it 'redirects to the location returned by a block without arguments' do
      post '/posts', params: { post: { title: 'New' } }
      expect(response).to redirect_to '/posts?created=1'
    end

    it 'responds with a block taking the responder' do
      post_record = Post.create!(title: 'Hello')
      patch "/posts/#{post_record.id}", params: { post: { title: 'Changed' } }
      expect(response).to redirect_to '/posts?updated=1'
    end
  end

  describe 'instance variables' do
    let(:resource) do
      namespace.register Post do
        member_action :duplicate do
          @post = resource.dup
          @post.title = 'Copy'
          render :new
        end

        controller do
          after_action only: [:index, :show, :new, :edit] do
            response.headers['X-Post'] = @post&.title.to_s
            response.headers['X-Posts'] = Array(@posts&.map(&:title)).join(',')
          end
        end
      end
    end

    let!(:post_record) { Post.create!(title: 'Hello') }

    it 'sets an ivar named after the resource on member actions' do
      get "/posts/#{post_record.id}"
      expect(response.headers['X-Post']).to eq 'Hello'
    end

    it 'sets an ivar named after the collection on index' do
      get '/posts'
      expect(response.headers['X-Posts']).to eq 'Hello'
    end

    # Arbo views resolve view assigns before helpers, so a @resource ivar
    # would shadow the resource helper and leave views on the original record.
    it 'renders a resource the action assigned to the named ivar', :aggregate_failures do
      get "/posts/#{post_record.id}/duplicate"
      expect(page).to have_css 'form#new_post'
      expect(page).to have_field 'post_title', with: 'Copy'
      expect(controller.instance_variable_defined?(:@resource)).to be false
    end
  end

  describe 'finder' do
    let(:resource) do
      namespace.register Post do
        config.finder = :find_by_title!
      end
    end

    it 'finds the resource with the given finder' do
      Post.create!(title: 'hello-world')
      get '/posts/hello-world'
      expect(response).to have_http_status(:ok)
      expect(page).to have_content 'hello-world'
    end
  end

  describe 'URL helpers' do
    let(:resource) do
      namespace.register Post do
        member_action :urls do
          # Called without arguments, resource helpers use the loaded resource.
          resource
          render plain: [
            resource_path, resource_path(resource), collection_path,
            new_resource_path, edit_resource_path, edit_resource_path(resource), new_resource_url
          ].join("\n")
        end
      end
    end

    it 'generates paths for the current resource and collection' do
      post_record = Post.create!(title: 'Hello')
      get "/posts/#{post_record.id}/urls"
      expect(response.body.lines.map(&:chomp)).to eq [
        "/posts/#{post_record.id}", "/posts/#{post_record.id}", '/posts', '/posts/new',
        "/posts/#{post_record.id}/edit", "/posts/#{post_record.id}/edit", 'http://www.example.com/posts/new'
      ]
    end
  end

  describe 'belongs_to' do
    let(:resource) do
      namespace.register Post do
        belongs_to :user
        permit_params :title

        member_action :urls do
          resource
          render plain: [
            resource_path, collection_path, new_resource_path, parent.id, parent?
          ].join("\n")
        end
      end
    end

    let(:user) { User.create!(first_name: 'Jane') }
    let(:other_user) { User.create!(first_name: 'John') }
    let!(:own_post) { Post.create!(title: 'Mine', author: user) }
    let!(:other_post) { Post.create!(title: 'Theirs', author: other_user) }

    it 'scopes index to the parent' do
      get "/users/#{user.id}/posts"
      expect(response).to have_http_status(:ok)
      expect(page).to have_css 'td.col-title', text: 'Mine'
      expect(page).not_to have_css 'td.col-title', text: 'Theirs'
    end

    it 'finds members through the parent' do
      get "/users/#{user.id}/posts/#{other_post.id}"
      expect(response).to have_http_status(:not_found)
    end

    it 'raises when the parent does not exist' do
      get '/users/0/posts'
      expect(response).to have_http_status(:not_found)
    end

    it 'builds new resources through the parent' do
      post "/users/#{user.id}/posts", params: { post: { title: 'New' } }
      new_post = Post.last
      expect(new_post.author).to eq user
      expect(response).to redirect_to "/users/#{user.id}/posts/#{new_post.id}"
    end

    it 'redirects to the nested collection on destroy' do
      delete "/users/#{user.id}/posts/#{own_post.id}"
      expect(response).to redirect_to "/users/#{user.id}/posts"
    end

    it 'exposes the parent and nested URL helpers' do
      get "/users/#{user.id}/posts/#{own_post.id}/urls"
      expect(response.body.lines.map(&:chomp)).to eq [
        "/users/#{user.id}/posts/#{own_post.id}", "/users/#{user.id}/posts",
        "/users/#{user.id}/posts/new", user.id.to_s, 'true'
      ]
    end

    it 'sets an ivar named after the parent' do
      get "/users/#{user.id}/posts/#{own_post.id}/urls"
      expect(controller.instance_variable_get(:@user)).to eq user
    end

    context 'with a finder' do
      let(:resource) do
        namespace.register Post do
          belongs_to :user, finder: :find_by_first_name!
        end
      end

      it 'finds the parent with the finder' do
        get '/users/Jane/posts'
        expect(response).to have_http_status(:ok)
        expect(page).to have_css 'td.col-title', text: 'Mine'
        expect(page).not_to have_css 'td.col-title', text: 'Theirs'
      end
    end

    context 'with a deprecated option' do
      let(:resource) do
        ActiveAdmin::Deprecation.deprecator.silence do
          namespace.register Post do
            belongs_to :user, collection_name: :users
          end
        end
      end

      it 'still scopes to the parent' do
        get "/users/#{user.id}/posts"
        expect(page).to have_css 'td.col-title', text: 'Mine'
        expect(page).not_to have_css 'td.col-title', text: 'Theirs'
      end
    end

    context 'without an index action' do
      let(:resource) do
        namespace.register Post do
          belongs_to :user
          actions :show, :destroy
        end
      end

      it 'redirects to the parent on destroy' do
        delete "/users/#{user.id}/posts/#{own_post.id}"
        expect(response).to redirect_to "/users/#{user.id}"
      end
    end

    context 'when optional' do
      let(:resource) do
        namespace.register Post do
          belongs_to :user, optional: true

          member_action :urls do
            resource
            render plain: [resource_path, collection_path, new_resource_path, parent_path.to_s].join("\n")
          end
        end
      end

      it 'generates unnested URLs without a parent' do
        get "/posts/#{own_post.id}/urls"
        expect(response.body.lines.map(&:chomp)).to eq [
          "/posts/#{own_post.id}", '/posts', '/posts/new'
        ]
      end

      it 'generates nested URLs with a parent' do
        get "/users/#{user.id}/posts/#{own_post.id}/urls"
        expect(response.body.lines.map(&:chomp)).to eq [
          "/users/#{user.id}/posts/#{own_post.id}", "/users/#{user.id}/posts",
          "/users/#{user.id}/posts/new", "/users/#{user.id}"
        ]
      end

      it 'lists all resources without a parent' do
        get '/posts'
        expect(page).to have_css 'td.col-title', text: 'Mine'
        expect(page).to have_css 'td.col-title', text: 'Theirs'
      end

      it 'scopes to the parent when given' do
        get "/users/#{user.id}/posts"
        expect(page).to have_css 'td.col-title', text: 'Mine'
        expect(page).not_to have_css 'td.col-title', text: 'Theirs'
      end
    end
  end

  describe 'page belongs_to' do
    let(:resource) do
      namespace.register_page 'Status' do
        belongs_to :user
        content { para "Status for #{helpers.parent.first_name}" }
      end
    end

    it 'exposes the parent to the page' do
      user = User.create!(first_name: 'Jane')
      get "/users/#{user.id}/status"
      expect(response).to have_http_status(:ok)
      expect(page).to have_content 'Status for Jane'
    end
  end
end
