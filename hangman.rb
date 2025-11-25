# Load dictionary of valid words from file
DICTIONARY = []
File.foreach('./google-10000-english-no-swears.txt') do |line|
  DICTIONARY << line.chomp
end

# Main game logic and flow control
class Game
  attr_reader :player, :correct_guesses, :secret_word, :incorrect_guesses

  def initialize
    @winner = nil
    @correct_guesses = {}
    @incorrect_guesses = []
    @rounds = 7
    @rounds_remaining = @rounds
    @secret_word = []
    @board = Board.new
  end

  # Main game loop: setup, play rounds, and display result
  def play
    setup_player
    puts "Welcome to hangman #{@player.name}"
    select_secret_word
    until game_over?
      @board.display
      player_guess
      @board.rounds_remaining = @rounds_remaining
    end
    if @winner == @player
      puts 'You won!'
    else
      puts 'You lost'
      puts "The secret word was: #{@secret_word.join}"
    end
  end

  # Initialize player with name input
  def setup_player
    @player = Player.new
  end

  # Get and validate player letter guess, update game state
  def player_guess
    puts 'guess a letter'
    input = gets.chomp
    unless input.length == 1 && input.match?(/[a-z]/i)
      puts 'invalid input'
      return
    end

    letter = input.upcase
    indexes = letter_in_word(letter)

    # Track correct or incorrect guess
    if indexes
      add_to_correct_guesses(indexes)
    else
      add_to_incorrect_guesses(letter)
    end
  end

  # Select a random word from dictionary (6-12 characters)
  def select_secret_word
    word = nil
    word = DICTIONARY.sample until word && word.length > 5 && word.length <= 12

    word = word.upcase
    word.split('').each do |char|
      @secret_word << char
    end

    @board.secret_word = @secret_word
  end

  # Find all positions of guessed letter in secret word
  def letter_in_word(letter)
    indexes = []
    @secret_word.each_with_index do |char, idx|
      indexes << idx if char == letter
    end

    return indexes unless indexes.empty?
    nil
  end

  # Store correct guess and update board
  def add_to_correct_guesses(indexes)
    indexes.each do |i|
      @correct_guesses[i] = @secret_word[i]
    end
    @board.correct_guesses = @correct_guesses
  end

  # Store incorrect guess, decrement rounds, and update board
  def add_to_incorrect_guesses(letter)
    @incorrect_guesses << letter
    @rounds_remaining -= 1
    @board.incorrect_guesses = @incorrect_guesses
  end

  # Check win condition (all letters guessed) or lose condition (no rounds left)
  def game_over?
    if @correct_guesses.length == @secret_word.length
      @winner = @player
      true
    else
      @rounds_remaining <= 0
    end
  end
end

# Manages game state display (stickman, word progress, guesses)
class Board
  attr_accessor :correct_guesses, :incorrect_guesses, :rounds_remaining, :secret_word

  def initialize
    @correct_guesses = {}
    @incorrect_guesses = []
    @rounds_remaining = nil
    @secret_word = []
  end

  # Draw hangman ASCII art based on remaining rounds and display game state
  def display
    stickman_lines = [
      '  O',
      '  |',
      ' /|\\',
      '  |',
      ' / \\',
      '  /',
      ' /'
    ]

    # Calculate how many body parts to show
    lines_to_show = 7 - (@rounds_remaining || 7)

    puts '┌─────────┐'

    stickman_lines.each_with_index do |line, idx|
      if idx < lines_to_show
        puts "│#{line.ljust(9)}│"
      else
        puts '│         │'
      end
    end

    puts '└─────────┘'

    # Display secret word with guessed letters revealed and blanks for missing letters
    printed = @secret_word.each_with_index.map do |_char, idx|
      @correct_guesses[idx] || '_'
    end

    puts printed.join(' ')
    puts "Incorrect guesses: #{@incorrect_guesses.join(', ')}"
  end
end

# Represents the player and handles name input
class Player
  attr_reader :name

  def initialize
    puts "what's your name?"
    @name = gets.chomp
  end
end

# Start the game
Game.new.play
