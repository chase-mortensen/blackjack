local suits = {"Hearts", "Diamonds", "Clubs", "Spades"}
local ranks = {"A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"}
local deck = {}
local playerHand = {}
local dealerHand = {}
local gameState = "playing"
local playerScore = 0
local dealerScore = 0

function love.load()
    love.window.setTitle("Blackjack")
    love.graphics.setDefaultFilter("nearest", "nearest")
    initializeDeck()
    dealInitialCards()
end

function initializeDeck()
    deck = {}
    for _, suit in ipairs(suits) do
        for _, rank in ipairs(ranks) do
            table.insert(deck, {suit = suit, rank = rank})
        end
    end
    shuffleDeck()
end

function shuffleDeck()
    for i = #deck, 2, -1 do
        local j = love.math.random(i)
        deck[i], deck[j] = deck[j], deck[i]
    end
end

function dealCard(hand)
    if #deck > 0 then
        local card = table.remove(deck, 1)
        table.insert(hand, card)
        return card
    end
end

function getCardValue(card)
    if card.rank == "A" then
        return 11
    elseif card.rank == "J" or card.rank == "Q" or card.rank == "K" then
        return 10
    else
        return tonumber(card.rank)
    end
end

function calculateHandValue(hand)
    local value = 0
    local aces = 0
    
    for _, card in ipairs(hand) do
        local cardValue = getCardValue(card)
        if card.rank == "A" then
            aces = aces + 1
        end
        value = value + cardValue
    end
    
    while value > 21 and aces > 0 do
        value = value - 10
        aces = aces - 1
    end
    
    return value
end

function dealInitialCards()
    playerHand = {}
    dealerHand = {}
    
    dealCard(playerHand)
    dealCard(dealerHand)
    dealCard(playerHand)
    dealCard(dealerHand)
    
    playerScore = calculateHandValue(playerHand)
    dealerScore = calculateHandValue(dealerHand)
end

function hit()
    if gameState == "playing" then
        dealCard(playerHand)
        playerScore = calculateHandValue(playerHand)
        
        if playerScore > 21 then
            gameState = "bust"
        elseif playerScore == 21 then
            stand()
        end
    end
end

function stand()
    if gameState == "playing" then
        gameState = "dealer_turn"
        
        while calculateHandValue(dealerHand) < 17 do
            dealCard(dealerHand)
        end
        
        dealerScore = calculateHandValue(dealerHand)
        
        if dealerScore > 21 then
            gameState = "dealer_bust"
        elseif dealerScore > playerScore then
            gameState = "dealer_wins"
        elseif playerScore > dealerScore then
            gameState = "player_wins"
        else
            gameState = "tie"
        end
    end
end

function newGame()
    gameState = "playing"
    initializeDeck()
    dealInitialCards()
end

function love.keypressed(key)
    if key == "h" and gameState == "playing" then
        hit()
    elseif key == "s" and gameState == "playing" then
        stand()
    elseif key == "n" and gameState ~= "playing" then
        newGame()
    end
end

function drawCard(card, x, y)
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("fill", x, y, 60, 80)
    love.graphics.setColor(0, 0, 0)
    love.graphics.rectangle("line", x, y, 60, 80)
    
    if card.suit == "Hearts" or card.suit == "Diamonds" then
        love.graphics.setColor(1, 0, 0)
    else
        love.graphics.setColor(0, 0, 0)
    end
    
    love.graphics.print(card.rank, x + 5, y + 5)
    love.graphics.print(card.suit:sub(1,1), x + 5, y + 20)
end

function drawHand(hand, x, y, hideFirst)
    for i, card in ipairs(hand) do
        if i == 1 and hideFirst then
            love.graphics.setColor(0.3, 0.3, 0.3)
            love.graphics.rectangle("fill", x + (i-1) * 70, y, 60, 80)
            love.graphics.setColor(0, 0, 0)
            love.graphics.rectangle("line", x + (i-1) * 70, y, 60, 80)
        else
            drawCard(card, x + (i-1) * 70, y)
        end
    end
end

function love.draw()
    love.graphics.setColor(0, 0.6, 0)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("BLACKJACK", 20, 20)
    
    love.graphics.print("Dealer:", 20, 60)
    if gameState == "playing" then
        drawHand(dealerHand, 20, 80, true)
        love.graphics.print("Score: ?", 20, 170)
    else
        drawHand(dealerHand, 20, 80, false)
        love.graphics.print("Score: " .. calculateHandValue(dealerHand), 20, 170)
    end
    
    love.graphics.print("Player:", 20, 220)
    drawHand(playerHand, 20, 240, false)
    love.graphics.print("Score: " .. playerScore, 20, 330)
    
    if gameState == "playing" then
        love.graphics.print("Press 'H' to Hit, 'S' to Stand", 20, 380)
    elseif gameState == "bust" then
        love.graphics.print("BUST! You lose. Press 'N' for new game", 20, 380)
    elseif gameState == "dealer_bust" then
        love.graphics.print("Dealer bust! You win! Press 'N' for new game", 20, 380)
    elseif gameState == "player_wins" then
        love.graphics.print("You win! Press 'N' for new game", 20, 380)
    elseif gameState == "dealer_wins" then
        love.graphics.print("Dealer wins! Press 'N' for new game", 20, 380)
    elseif gameState == "tie" then
        love.graphics.print("It's a tie! Press 'N' for new game", 20, 380)
    end
end