-- title:  Coin Grab
-- author: Bear Thorne
-- desc:   Grab the coin before the cpu does
-- script: lua

--VARIABLES

--we will be defining the directions
--in the game for moving the enemy.
DIRECTIONS={
           {x= 0,y=-1}, --up
           {x= 0,y= 1}, --down
           {x=-1,y= 0}, --left
           {x= 1,y= 0}} --right

--we will be skipping frames to reduce
--the game speed. GAMESPEED just says
--how many frames to skip.
GAMESPEED = 8

--tic-80 references its 16 color pallete
--by number, so we will be assigning each
--colors number to a variable with the
--appropriate name. this will make using
--colors in our code easier.
      BLACK=0
   DARK_RED=1
  DARK_BLUE=2
  DARK_GRAY=3
      BROWN=4
 DARK_GREEN=5
        RED=6
 LIGHT_GRAY=7
 LIGHT_BLUE=8
     ORANGE=9
  BLUE_GREY=10
LIGHT_GREEN=11
      PEACH=12
       CYAN=13
     YELLOW=14
      WHITE=15

--this will be the coordinates we use
--to place the player when respawning
PLAYER_RESPAWN_POINT={x=2,y=2}

--this is the coordinates for the
--enemys spawn point
ENEMY_RESPAWN_POINT={x=28,y=15}

--to save some typing, i usually define
--the init() function in the variables
--section. now i can declare the variables
--and initialize them at the same time.
--so here goes...
function init()
  gameover=false
  player={
    id="player",
    x=2,
    y=2,
    lives=3,
    score=0
  }

  enemy={
    id="enemy",
    x=28,
    y=15,
    score=0
  }

  coin={
    x=0,
    y=0,
  }

  clock=0

  spawncoin()
  --we will be defining spawncoin() in a
  --minute, but we will have to perform
  --this whenever the game starts.
end

--FUNCTIONS

--we will be passing players and coins
--or players and enemies to this function
--and asking wether they are occupying
--the same map coordinates. that's how
--we can check for collision.
function collision(body1,body2)

  if (body1.x == body2.x and body1.y == body2.y) then
    return true --true means they have collided

  else
    return false--false means they haven't collided
  end
end

--we need to randomly spawn a coin on
--the map, but not where the player or
--enemy are. this function will do that
function spawncoin()

  --the coins x coordinates will be
  --randomly chosen from 0-29, which is
  --the width of the game board.
  coin.x=math.random(0,29)

  --and the coins y coordinates will be
  --randomly chosen from 0-16, which is
  --the height of the game board.
  coin.y=math.random(0,16)

  --now we must make sure the coin isn't
  --colliding with the player or enemy.
  --we will call collision(). yeah, you
  --can call a function from inside
  --another function...inception, right?!
  if collision(coin,player) or collision(coin,enemy) then
    spawncoin()

  --this means it call itself and starts
  --over. respawning a coin in another spot
  --until it finds a free space.
  end
end

--now let's make a function to respawn
--a player or enemy based on the
--argument passed to it.
function respawn(body)

  --if body is the player then...
  if body.id=="player" then

    --respawn player at PLAYER_RESPAWN_POINT
    body.x=PLAYER_RESPAWN_POINT.x
    body.y=PLAYER_RESPAWN_POINT.y

  --if body is the enemy then...
  elseif body.id=="enemy" then

    --respawn enemy at ENEMY_RESPAWN_POINT
    body.x=ENEMY_RESPAWN_POINT.x
    body.y=ENEMY_RESPAWN_POINT.y
  end
end

--now we need to move the enemy
function moveenemy()

  --pick a random direction from DIRECTIONS
  random=math.random(1,4)
  dir=DIRECTIONS[random]
  --check if the enemy will move out of the screen
  if enemy.x+dir.x < 29 and enemy.x+dir.x > 0 and
    enemy.y+dir.y < 16 and enemy.y+dir.y > 0 then

    --move enemy in the approved direction
    enemy.x=enemy.x+dir.x
    enemy.y=enemy.y+dir.y

  --if the move isn't valid then...
  else
    --call moveenemy() again.
    moveenemy()
  end
end

--now we will make a function that will analyze input,
--check if the move is valid, and then move the player
--accordingly.
function moveplayer()
  --if the player presses 'up' and they
  --aren't at the top already then...
  if btn(0) and player.y>0 then

    --move player up by 1
    player.y=player.y-1

  --if the player presses 'down' and
  --they aren't at the bottom already.
  elseif btn(1) and player.y<16 then

    --move player down by 1
    player.y=player.y+1

  --if the player presses 'left' and
  --they aren't at the far left.
  elseif btn(2) and player.x>0 then

    --move player left by 1
    player.x=player.x-1

  --if the player presses 'right' and
  --they aren't at the far right.
  elseif btn(3) and player.x<29 then

    --move player right by 1
    player.x=player.x+1
  end
end

--now we will write a function for drawing
--the game graphics.
function draw()

  --first we need to clear the screen of
  --all previous graphics and fill it
  --with light grey
  cls(BLUE_GREY)

  --place a blue 8x8 square at the players
  --current position.
  rect(player.x*8,player.y*8,8,8,LIGHT_BLUE)

  --place a red 8x8 square at the enemys
  --current position
  rect(enemy.x*8,enemy.y*8,8,8,RED)

  --place a yellow 3x5 circle at the coins
  --current positio
  circ(coin.x*8+4,coin.y*8+4,3,YELLOW)

  --last we want to draw the scores of
  --the player and enemy. plus the lives
  --of the player remaining.
  print("P="..player.score,3,3,LIGHT_BLUE)
  print("E="..enemy.score,220,3,RED)
  print("Lives="..player.lives,3,9,LIGHT_BLUE)

  --you'll notice that we're multiplying
  --the coordinates by 8. this is just
  --because we are displaying a 16x29
  --board on a 128x232 display. so if we
  --multiply the coordinates by 8 we get
  --the appropriate pixel coordinates.
  --if you're confused then try changing
  --it from 8 to something smaller.
end

--now let's put everything together in
--the game loop!!!

--initialize the game first
init()
function TIC()

  --this is where we use frame skipping
  --to bring the game speed down to a
  --reasonable level.
  --this works by dividing clock by
  --GAMESPEED and only executing the game
  --loop if the remainder is zero.
  if clock%GAMESPEED==0 then

    --this is the main part of the game loop

    --if a game over hasn't happened.
    if not gameover then

      --move the player
      moveplayer()

      --move the enemy
      moveenemy()

      --check for player/coin collision
      if collision(player,coin) then

        --add 1 to the player score
        player.score=player.score+1

        --spawn another coin
        spawncoin()

        --respawn player at spawn point
        respawn(player)

      --check for enemy/coin collision
      elseif collision(enemy,coin) then

        --add 1 to the enemys score
        enemy.score=enemy.score+1

        --spawn another coin
        spawncoin()

        --respawn enemy at spawn point
        respawn(enemy)

      --check for enemy/player collision
      elseif collision(player,enemy) then

        --respawn player and enemy
        respawn(player)
        respawn(enemy)

        --subtract a life from player
        player.lives=player.lives-1

        --check for game over
        if player.lives==0 then
          gameover=true
        end
      end

    --else if a game over has happened
    elseif gameover then

      --reset the game
      init()

    end

    --now that all the data is updated we
    --will call the draw() function to
    --update the game graphics.
    draw()

  end

  --add 1 to clock before finishing the
  --game loop
  clock=clock+1
end
