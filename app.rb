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

    post '/todos/:id/ready' do |id|
      db.execute("UPDATE todos SET completed = 1 - completed WHERE id = ?", id)
      redirect("/todos")
    end 

    post '/todos/:id/delete' do |id|
      db.execute("DELETE FROM todos WHERE id=?", id)
      redirect("/todos")
    end 

    get '/todos/:id' do |id|
      @todo = db.execute('SELECT * FROM todos WHERE id=?',id).first
      @category = db.execute('SELECT * FROM categories WHERE id=?', @todo['category_id']).first
      ap @todo
      ap @category
      erb(:'todos/show')
    end
     get '/todos/:id/edit' do |id|
      @todo = db.execute('SELECT * FROM todos WHERE id=?',id).first
      @categories = db.execute('SELECT * FROM categories')
      ap @todo
      ap @categories
      erb(:'todos/edit')
    end
    post '/todos/:id/edit' do |id|
      db.execute("UPDATE todos SET name=?, description=?, category_id=? WHERE id=?",[params["name"],params["description"],params["category_id"],params["id"]])
      redirect("/todos")
    end

    get '/categories' do
      @categories = db.execute("SELECT * FROM categories")
      erb(:'categories/index')
    end

    post '/categories/:id/delete' do |id|
      db.execute("DELETE FROM categories WHERE id=?", id)
      redirect("/categories")
    end 

    post '/categories' do
      ap params
      db.execute("INSERT INTO categories (name) VALUES (?)",[params["name"]])
      redirect("/categories")
    end
end
