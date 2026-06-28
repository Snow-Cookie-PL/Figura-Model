local animatedText = require("animatedText")

animations.Rings.spin:play()
models:setSecondaryRenderType("EMISSIVE_SOLID")

--hide vanilla cape model
vanilla_model.CAPE:setVisible(false)

--hide vanilla armor model
vanilla_model.ARMOR:setVisible(false)

--hide vanilla elytra model
vanilla_model.ELYTRA:setVisible(true)

nameplate.ALL:setText('{"text":"","extra":[{"text":"S","color":"#FFF800","bold":true},{"text":"n","color":"#CCC600","bold":true},{"text":"o","color":"#999500","bold":true},{"text":"w","color":"#666300","bold":true},{"text":"_","color":"#333200","bold":true},{"text":"C","color":"#000000","bold":true},{"text":"o","color":"#0F0033","bold":true},{"text":"o","color":"#1E0066","bold":true},{"text":"k","color":"#2E0099","bold":true},{"text":"i","color":"#3D00CC","bold":true},{"text":"e","color":"#4C00FF","bold":true}]}')

nameplate.Entity:hasOutline(black) 

-- Auto generated script file --

vanilla_model.PLAYER:setVisible(false)

local runLater = require("runLater")

--  Expressive
--      Idle
--          Blink

local BlinkCheck = 80
function events.tick()
    BlinkCheck = (BlinkCheck + math.random(0,3)) % 100	--Blink frequency
	--log(BlinkCheck)
    if BlinkCheck == 0 then
        animations.model.blink:play()
        --log("DEBUG: Blink")
    end
end

function pings.BlinkOverride()
	BlinkCheck = 1
	IdleCheck = 1
end

local IdleRNG = {
	animations.model.idle1,
	animations.model.idle2,
	animations.model.idle3,
	animations.model.idle4
	}
function pings.IdlePose()
	IdleRNG[math.random(#IdleRNG)]:play()
end

local isScared = false

local IdleCheck = 80
function events.tick()
	IdleCheck = (IdleCheck + math.random(0,5)) % 200	--Idle pose frequency
	if IdleCheck == 0 then
		if isScared == false then
			pings.IdlePose()
			pings.BlinkOverride()
		end
	end
end

function pings.ScaredEmote()
	animations.model.scared:play()
	runLater(100, function()
		animations.model.scared:stop()
		isScared = false
	end)
end

function events.tick()
	if player:getHealth() < 7 then
		animations.model.dying:play()
	end
	if player:getHealth() > 6 then
		animations.model.dying:stop()
	end
end

function events.damage()
	isScared = true
	pings.ScaredEmote()
end

--      Moving
--          Eye Movement (ty purpledeni & techno573)

function events.tick()
	--Move right eye
	models.model.root.Head.eyes.eyeR:setPos(math.clamp(((player:getRot(delta).y - player:getBodyYaw(delta) + 180) % 360 - 180)/90,-0.3,0.5), ((player:getRot(delta).x - 180) % 360 - 180)/(180 - 360), 0)
	--Move left eye
	models.model.root.Head.eyes.eyeL:setPos(math.clamp(((player:getRot(delta).y - player:getBodyYaw(delta) + 180) % 360 - 180)/90,-0.5,0.3), ((player:getRot(delta).x - 180) % 360 - 180)/(180 - 360), 0)
	--Move eyelids
	models.model.root.Head.eyes.eyelids:setPos(0, ((player:getRot(delta).x - 180) % 360 - 180)/(180 - 360)+0.1, 0)
end

-- Auto generated script file --

--hide vanilla cape model
vanilla_model.CAPE:setVisible(false)
wheel = 0 
function events.DAMAGE()
     animations.Wheel.wheel:play()
    wheel = wheel + 1
    if wheel == 8 then
    sounds:playSound("wheel",player:getPos(),1,1)
    wheel = 0
         end
end

--keybind for creating the clones. change "key.keyboard.j" to your desired key if you want to change it
local Clones = keybinds:newKeybind("Clone","key.keyboard.j",false)

local hasClones = false
--random function
local function rng()
    return math.random(-100,100)/100
end

--Clears all herobrines
local function clearAllBodies()
    for _,v in pairs(models.model:getChildren()) do
        if v:getParentType() == "World" and v:getName() ~= "Laggybrine" then
            v:remove()
        end
    end
end

--clears a specific herobrine
local function clearBody(name)
    for _,v in pairs(models.model:getChildren()) do
        if v:getName() == name then
            v:remove()
        end
    end
end

--Sets the facing of all clone herobrines
local function brineFacing()
    for _,v in pairs(models.model:getChildren()) do
        if v:getParentType() == "World" and v:getName() ~= "Laggybrine" and v["Head"..v:getName()] ~= nil then
            local playerdist = 10000
            local playerpos
            for _,p in pairs(world.getPlayers()) do
                if playerdist > (p:getPos() - v:getPos()/16):length() then
                    playerdist = (p:getPos() - v:getPos()/16):length()
                    playerpos = vec(p:getPos().x,p:getEyeY()-1,p:getPos().z)
                end
            end
            if playerpos ~= nil then
                local dirvec = playerpos - v:getPos()/16
                local rotangle = math.atan(dirvec.x/dirvec.z)
                if dirvec.z > 0 then 
                    rotangle = rotangle + math.pi
                end
                if rotangle*180/math.pi - v:getRot().y > 45 then
                    v:setRot(v:getRot()+vec(0,45,0))
                elseif rotangle*180/math.pi - v:getRot().y < -45 then
                    v:setRot(v:getRot()-vec(0,45,0))
                end
                v["Head"..v:getName()]:setRot(vec(math.atan(dirvec.y/dirvec.xz:length())*180/math.pi,rotangle*180/math.pi,0)-v:getRot())
            end
        end
    end
end

--Creates Herobrines
local function copyBody(name,pos,rot)
    models.model:newPart(name,"WORLD")
    for _,v in pairs(models.model:getChildren()) do
        if v:getParentType() ~= "World" then
            models.model[name]:addChild(v:copy(v:getName()..name))
        end
    end
    models.model[name]:setPos(pos):setPivot(0,0,0):setRot(rot)
    for _,v in pairs(models.model[name]:getChildren()) do
        v:setParentType("NONE")
    end
end

--Creates a herobrine with a specified player's name
local function createBrine(plr)
    local randomrot = rng()
    local randomdist = rng()+1.5
    local randompos = vec(math.sin(randomrot*math.pi),0,math.cos(randomrot*math.pi))*160*randomdist
    local playerpos = plr:getPos()*16
    local foundblock = false
    while not foundblock do
        while not foundblock and randompos.y < 96 do
            if world.getBlockState((randompos+playerpos)/16):hasCollision() or world.getBlockState((randompos+playerpos)/16+vec(0,1,0)):hasCollision() then
                randompos=randompos+vec(0,16,0)
            else
                foundblock = true
            end
        end
        if not foundblock then
            randomrot = rng()
            randomdist = rng()+1.5
            randompos = vec(math.sin(randomrot*math.pi),0,math.cos(randomrot*math.pi))*160*randomdist
        end
    end
    while not world.getBlockState((randompos+playerpos)/16+vec(0,-1,0)):hasCollision() do
        randompos = randompos - vec(0,16,0) 
    end
    randompos = randompos + vec(0,1,0)
    pings.copyBody(plr:getName(),playerpos+randompos,vec(0,randomrot*180,0))
end

--Spawns a watching herobrine for every nearby player
local function FindThem()
    for _,v in pairs(world.getPlayers()) do
        createBrine(v)
    end
end

--Moves the laggy herobrine
local function lagMovement()
    models.model.Laggybrine:setPos(player:getPos()*16):setRot(vec(0,-player:getRot().y,0))
end

--Hides herobrine's body for laggy movement
local function hideBody(vis)
    if vis then
        for _,v in pairs(models.model:getChildren()) do
            if v:getParentType() ~= "World" then
                v:setVisible(false)
            end
        end
    else
        for _,v in pairs(models.model:getChildren()) do
            if v:getParentType() ~= "World" then
                v:setVisible(true)
            end
        end
    end
end
pings.hideBody = hideBody

--Sets herobrine's movement to be laggy (hides brine but creates a copy representing his position at time intervals)
local function lagMoveToggle(val)
    if val then
        pings.copyBody("Laggybrine",player:getPos()*16,vec(0,player:getLookDir().x*180/math.pi,0))
    else
        pings.clearBody("Laggybrine")
    end
end

--Armour visible toggle
local function visibleArmour(vis)
    vanilla_model.ARMOR:setVisible(vis)
end
pings.visibleArmour = visibleArmour

--action wheel
local page1 = action_wheel:newPage()
local armourToggle = page1:newAction()
    :title("Show Armour")
    :toggleTitle("Hide Armour")
    :item("minecraft:diamond_helmet")
    :hoverColor(0.6,0.4,0.4)
    :onToggle(function() pings.visibleArmour(true) end)
    :onUntoggle(function() pings.visibleArmour(false) end)
local ScaryTeleport = page1:newAction()
    :title("Strafe movement")
    :toggleTitle("Normal movement")
    :item("minecraft:string")
    :hoverColor(0.6,0.4,0.4)
    :onToggle(function() 
        lagMoveToggle(true)
        pings.hideBody(true)
    end)
    :onUntoggle(function()
        lagMoveToggle(false)
        pings.hideBody(false)  
    end)


pings.copyBody = copyBody
pings.clearAllBodies = clearAllBodies
pings.clearBody = clearBody
pings.brineFacing = brineFacing
pings.lagMovement = lagMovement
local TickCount = 0
function events.tick()
TickCount = TickCount + 1
    --teleports brine away if someone gets too close
    for _,v in pairs(models.model:getChildren()) do
        if v:getParentType() == "World" and v:getName() ~= "Laggybrine" then
            for _,p in pairs(world.getPlayers()) do
                if (p:getPos() - v:getPos()/16):length() < 3 then
                    pings.clearBody(v:getName())
                    for _,plr in pairs(world.getPlayers()) do
                        if plr:getName() == v:getName() then
                            createBrine(plr)
                        end
                    end
                end
            end
        end
    end
    if TickCount%2 == 0 and hasClones then
        pings.brineFacing()
    end
    if TickCount%10 == 0 and models.model.Laggybrine ~= nil then
        pings.lagMovement()
    end
end

--doesnt render fire when laggy movement is enabled and doesnt render laggy herobrine in 1st person
function events.render(delta,context)
    action_wheel:setPage(page1)
    if context == "RENDER" or context == "FIRST_PERSON" then
        for _,v in pairs(models.model:getChildren()) do
            if v:getParentType() == "World" and v:getName() == "Laggybrine" then
                v:setVisible(context == "RENDER")
            end
        end
    end
    if models.model.Laggybrine ~= nil then
        renderer:setRenderFire(false)
    else
        renderer:setRenderFire(true)
    end
end

--find them activation
Clones.press = function()
    if player:isLoaded() then
        if hasClones then
            pings.clearAllBodies()
        else
            FindThem()
        end
        hasClones = not hasClones
    end
end
