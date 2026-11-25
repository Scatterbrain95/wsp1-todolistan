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

    get '/todos' do        
        @todos = db.execute('SELECT todos.*, categories.name AS category_name FROM todos INNER JOIN categories ON category_id = categories.id')
        @categories = db.execute('SELECT * FROM categories')

        ap @todos
        erb(:'todos/index')

    end

    post '/todos' do
      ap params
      db.execute("INSERT INTO todos (name,description,category_id) VALUES (?,?,?)",[params["name"],params["description"],params["category_id"]])
      redirect("/todos")
    end

    get '/todos/:id' do |id|
      @todo = db.execute('SELECT * FROM todos WHERE id=?',id).first
      @category = db.execute('SELECT * FROM categories WHERE id=?', @todo['id']).first
      erb(:'todos/show')
    end

end
