require 'debug'
require "awesome_print"

class App < Sinatra::Base
    register Sinatra::Reloader

    def db
      return @db if @db

      @db = SQLite3::Database.new(DB_PATH)
      @db.results_as_hash = true

      return @db
    end

    get '/' do
        @todos = db.execute("SELECT * FROM todos")
        erb(:'todos/index')
    end

    get '/new' do 
      erb :"todos/new"
    end

    post '/' do
      name, desc, comp = params["name"], params["description"], params["completed"]
      db.execute("INSERT INTO todos (name, description, completed) VALUES (?, ?, ?)",[name, desc, comp])
      redirect("/")
    end

    get '/:id' do |id|
        @todos = db.execute('SELECT * FROM todos WHERE id=?', id).first
        erb(:"todos/show")
    end

    get '/:id/edit' do | id |
      @todo = db.execute('SELECT * FROM todos WHERE id=? ORDER BY name ASC',id).first
      erb :"todos/edit"
    end

    post "/:id/update" do | id |
      name, desc, comp = params["name"], params["desc"], params["comp"]
      db.execute("UPDATE todos SET name =?, description =?, completed =? WHERE id =?", [name, desc, comp, id])
      redirect("/")
    end

    post '/:id/delete' do |id|
      db.execute("DELETE FROM todos WHERE id =?", id)
      redirect("/")
    end
end
