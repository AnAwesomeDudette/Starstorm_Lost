--Wrestled with a bear bare-fisted and, well, bear was buried with utmost respect.
local path = "Survivors/Brawler/"

function enemyFindNearestRangeOther(x1,y1,x2,y2,x,y,host,minX)
	local aFind = ParentObject.find("actors"):findAllRectangle(x1, y1, x2, y2)
	local minDist = 200

	local aN = nil
	
	local aX = {x = host.x+(50*host.xscale),y = host.y}
	
	local nactors = {}
	for _, aactor in ipairs(aFind) do
		if aactor:get("team") ~= host:get("team") then
			table.insert(nactors, aactor)
		end
	end
	
	for _, actor in ipairs(aFind) do
		if actor:get("team") ~= host:get("team") and (host:getData().targetChosen ~= actor) then
				local dist = distance(x,y,actor.x,actor.y)
				if dist < minDist then
					aN = actor
					minDist = dist
				end
		end
	end
	
	if not aN then
		for _, actor in ipairs(aFind) do
			if actor:get("team") ~= host:get("team") and (host:getData().targetChosen ~= actor) then
					local dist = distance(x,y,actor.x,actor.y)
					if dist < minDist then
						aN = actor
						minDist = dist
					end
			end
		end
	end
	
	if #nactors == 0 then 
		return nil
	else
		return aN
	end
end

local BrawlDust = Sprite.load("SBrawl_Dust", path.."bDust", 1, 1, 1)
-- BrawlDust
par.BrawlDust = ParticleType.new("BrawlDust")
par.BrawlDust:sprite(BrawlDust, true, true, false)
par.BrawlDust:size(0.0002, 0.5, 0.005, 0.005)
par.BrawlDust:life(30, 15)
par.BrawlDust:direction(45, 145, 0, 1)
par.BrawlDust:alpha(0.1, 0.6, 0)
par.BrawlDust:angle(0, 360, 0.5, 0, true)
par.BrawlDust:gravity(0.0008, 90)
par.BrawlDust:color(Color.RED, Color.PURPLE,Color.RED)
par.BrawlDust:additive(true)	
par.BrawlDust:speed(0.5, 1, -0.015, -0.01)


local sprite_none = Sprite.load("buff_none", path.."sprite_none", 1, 1, 1)
local sprBrawlerRockBig = Sprite.load("brawlerRockBig", path.."brawlerRock", 1, 8, 9)
local sprBrawlerRockSmall = Sprite.load("brawlerRockSmall", path.."brawlerRockSmall", 1, 6, 3)
local sprBrawlerSlam = Sprite.load("sBrawlerSlam", path.."sBrawlerSlam", 6, 61, 37)



local grappleBlacklist = {
	[obj.GolemG] = true,
	[obj.Boar] = true,
	[obj.Ifrit] = true,
	[obj.WormBody] = true,
	[obj.WurmBody] = true,
	[obj.Turtle] = true,
	[Object.find("Squall Elver Body", "Starstorm")] = true,
	[Object.find("TotemPart", "Starstorm")] = true,
	[Object.find("Wyvern", "Starstorm")] = true,
	[Object.find("WyvernHead", "Starstorm")] = true,
	[Object.find("WyvernTail", "Starstorm")] = true,
}

local grappleBlacklistUnSceptered = {
	[obj.Boss1] = true,
	[obj.Boss3] = true,
	[obj.WispB] = true,
	[obj.ImpG] = true,
	[obj.WormHead] = true,
	[obj.WurmHead] = true,
	[obj.LizardG] = true,
	[obj.GiantJelly] = true,
	[obj.Scavenger] = true,
	[Object.find("SandCrabKing", "Starstorm")] = true,
	[Object.find("Eye", "Starstorm")] = true,
	[Object.find("Squall Eel", "Starstorm")] = true,
}

buff.brawlerToss = Buff.new("brawlerToss")
buff.brawlerToss.sprite = sprite_none
buff.brawlerToss.subimage = 1

buff.brawlerToss:addCallback("step", function(actor, time)
	if actor:isValid() then
		local dirX = actor:getData().tossDirX
		if dirX then
			local newX = actor.x + (time * 0.09 * dirX)
			if not actor:collidesMap(newX, actor.y) then
				actor.x = newX
			end
		end
		local dirY = actor:getData().tossDirY
		if dirY then
			local newY = actor.y + (time * 0.09 * dirY)
			if not actor:collidesMap(actor.x, newY) then
				actor.y = newY
			end
		end
	end
end)


--Credit to bruh#6900 and swuff★#2224 for a great deal of visual design and mechanical design inspiration~! ^^
local Brawler = Survivor.new("Brawler")
--local sBrawlerShoot1 = Sound.load("BrawlerShoot1", path.."skill1")

local sprite = Sprite.load("Brawler_Idle", path.."idle", 1, 9, 10)

local sprDecoy = Sprite.load("Brawler_Decoy", path.."decoy", 1, 8, 10)
if math.chance(10) then
	sprDecoy = Sprite.load("Brawler_Classic", path.."idle", 1, 9, 9)
end

local sprites = { --my god you love to see it
	idle_1 = sprite,
	idle_2 = Sprite.load("Brawler_IdleGrab", path.."idle_2", 1, 9, 15),
	walk_1 = Sprite.load("Brawler_Walk", path.."walk", 8, 11, 13),
	walk_2 = Sprite.load("Brawler_WalkGrab", path.."walk_2", 8, 11, 20),
	jump_1 = Sprite.load("Brawler_Jump", path.."jump", 1, 9, 12),
	jump_2 = Sprite.load("Brawler_JumpGrab", path.."jump_2", 1, 9, 15),
	climb = Sprite.load("Brawler_Climb", path.."climb", 2, 6, 10),
	death = Sprite.load("Brawler_Death", path.."death", 9, 12, 12),
	decoy = sprDecoy,
	
	shoot1_1 = Sprite.load("Brawler_Shoot1_1", path.."shoot1_1", 6, 13, 20),
	shoot1_2 = Sprite.load("Brawler_Shoot1_2", path.."shoot1_2", 6, 13, 20),
	shoot1_3 = Sprite.load("Brawler_Shoot1_3", path.."shoot1_3", 9, 13, 20),
	shoot1_4 = Sprite.load("Brawler_Shoot1_4", path.."shoot1_4", 6, 11, 27),
	shoot2_1 = Sprite.load("Brawler_Shoot2_1", path.."shoot2_1", 6, 12, 24),
	shoot2_2 = Sprite.load("Brawler_Shoot2_2", path.."shoot2_2", 4, 14, 22),
	shoot3_1 = Sprite.load("Brawler_Shoot3_1", path.."shoot3_1", 7, 33, 19),
	shoot3_2 = Sprite.load("Brawler_Shoot3_2", path.."shoot3_2", 7, 11, 24),
	shoot4_1 = Sprite.load("Brawler_Shoot4_1", path.."shoot4_1", 11, 29, 12),
	shoot4_2 = Sprite.load("Brawler_Shoot4_2", path.."shoot4_2", 10, 15, 21),
	shoot4_3 = Sprite.load("Brawler_Shoot4_3", path.."shoot4_3", 5, 10, 10),
} --YOU LOVE TO SEE ITTTTTTTTTTTTTTTTTT YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA

local sprSkills = Sprite.load("Brawler_Skills", path.."skills", 9, 0, 0)
Brawler.loadoutSprite = Sprite.load("Brawler_Select", path.."select", 13, 2, 0)

Brawler.idleSprite = sprites.idle_1

-- Main menu sprite
Brawler.titleSprite = sprites.walk_1

Brawler:setLoadoutInfo(
[[The &y&Brawler&!& is a powerful melee fighter, trained in taking down enemies with his bare hands.
He specializes in single-target elimination, with his wide-range of &y&throws&!& and &y&finishing blows.&!&
String together attacks into relentless planet-busting combos,
leaving yourself the &lt&last man standing.&!&]], sprSkills)

Brawler:setLoadoutSkill(1, "Wave Pummel",
[[&y&Punch&!& enemies for &y&100% damage&!&. 
Every third hit knocks back enemies for &y&125% damage.&!&]])

Brawler:setLoadoutSkill(2, "Blazing Uppercut",
[[Take to the air, knocking up enemies for &y&250% damage,&!&
and &b&becoming invincible&!& for a short time.]])

Brawler:setLoadoutSkill(3, "Earthshatter Dive",
[[&y&Slam down into the ground,&!& dealing up to 
&y&1000% damage,&!& based on &b&falling speed.&!&]])

Brawler:setLoadoutSkill(4, "Power Grapple",
[[&b&Dash forwards,&!& &y&grabbing&!& onto an enemy. 
&r&All of your skills&!& change function if an &b&enemy is grabbed&!&.
You take &g&half damage&!& while grappling, grabbed foes take &r&double damage.&!&]])

Brawler.loadoutColor = Color.fromHex(0xEAB779)

Brawler.idleSprite = sprites.idle_1

Brawler.titleSprite = sprites.walk_1

Brawler.endingQuote = "..and so he left, wrestling with his past."

callback.register("postLoad", function()
	SurvivorVariant.setInfoStats(SurvivorVariant.getSurvivorDefault(Brawler), {{"Strength", 8}, {"Vitality", 5}, {"Toughness", 9}, {"Agility", 4}, {"Difficulty", 7}, {"Fluff", 7}})
	SurvivorVariant.setDescription(SurvivorVariant.getSurvivorDefault(Brawler), "Wrestled with a bear bare-fisted and, well, bear was buried with utmost respect.")
end)

Brawler:addCallback("init", function(player)
	local playerAc = player:getAccessor()
	local playerData = player:getData()
	
	playerData.punch = 0
	playerData.xx = 12
	playerData.yy = -12
	
	playerData.pounceCharge = 0 --counter used to increase strength of Charge Pounce when charging inputs are made
	playerData.pounceTimer = 0 --frame counter used to provide charge input window
	playerData.grabbing = false

	playerData.z_queue = 0
	playerData.grabVictim = -4
	playerData.grabRock = false
	
	playerAc.armor = playerAc.armor + 30
	
	player:setAnimations(sprites)
	
	if Difficulty.getActive() == dif.Drizzle then
		player:survivorSetInitialStats(160, 13, 5/60)
	else
		player:survivorSetInitialStats(140, 13, 1.2/60)
	end
	
	player:setSkill(1, "Wave Pummel","Punch enemies for 100% damage. \nEvery third hit knocks back enemies for 125% damage.",
	sprSkills, 1, 1)
		
	player:setSkill(2, "Blazing Uppercut","Punch upwards, taking to the air and knocking up enemies, dealing 250% damage, and becoming invincible for a short time.",
	sprSkills, 2, 3 * 60)
		
	player:setSkill(3, "Earthshatter Dive","Slam down into the ground, dealing up to 1000% damage, based on falling speed.",
	sprSkills, 3, 6 * 60)
		
	player:setSkill(4, "Power Grapple","Dash forwards, grabbing onto an enemy. \nAll of your skills change function if an enemy is grabbed.",
	sprSkills, 4, 5* 60)
end)

Brawler:addCallback("levelUp", function(player)
	player:survivorLevelUpStats(35, 3, 0.15/60, 3)
end)

Brawler:addCallback("scepter", function(player)
	if not player:getData().grabbing then
		player:setSkill(4,
			"Wrath of a Raging Bear",
			"Dash forwards, grabbing onto an enemy or Boss. \nAll of your skills change function and deal increased damage if an enemy is grabbed.",
			sprSkills, 9,
			5 * 60
		)
	end
end)

callback.register("preHit", function(damager,hit)
	if hit and hit:isValid() then
		local parent = damager:getParent()
		local damagerAc = damager:getAccessor()
		
		local mult = 2
		local dmg = damager:get("damage")*mult
		if hit:getData().brawlerGrapple then
			if dmg < hit:getAccessor().hp or (dmg >= hit:getAccessor().hp and not damager:getData().brawlerSoft) then
				local damage = damager:get("damage")*mult
				damager:set("damage",  damage) 
				damager:set("damage_fake", damage)
			else
				local damage = 0
				damager:set("damage",  damage) 
			end
		end
		
		if hit:getData().grabbing then
			local damage = damager:get("damage")/2
			damager:set("damage",  damage) 
			damager:set("damage_fake", damage)
		end
	end
end)

local objBrawlerTag = Object.new("brawlerTag")
objBrawlerTag.depth = -1.1
objBrawlerTag.sprite = sprite_none

local enemies = ParentObject.find("enemies")

objBrawlerTag:addCallback("create", function(self)
	local data = self:getData()
	data.team = "player"
	data.life = 60*1.5
	data.targetChosen = -4
	data.plummet = false
	self.visible = false
	data.hitEnemies = {}
	
end)

objBrawlerTag:addCallback("step", function(self)
	local data = self:getData()
	local selfAc = self:getAccessor()
	local enemy = enemyFindNearestRangeOther(self.x-16,self.y-16,self.x+16,self.y+16,self.x,self.y,self,32)
	local parent = self:getData().parent
	
	if data.targetChosen and data.targetChosen:isValid() then
		self.x = data.targetChosen.x
		self.y = data.targetChosen.y
		
		if data.parent and data.parent:isValid() then
			local xr, yr = 10 * self.xscale, 12 * self.yscale
			if enemy and enemy:isValid() then
				if enemy:get("team") ~= data.team and self:collidesWith(enemy, self.x, self.y) and not data.hitEnemies[enemy] then
				
					if misc.getOption("video.quality") > 1 then
						ParticleType.find("spark"):burst("middle", self.x, self.y, 2)
					end
					
					data.hitEnemies[enemy] = true
					local parent = data.parent
					local damager = parent:fireExplosion(self.x, self.y, 1, 1, 1, sprSparks, nil)
						damager:set("skin_newDamager", 1)
						damager:set("direction", parent:getFacingDirection())
			
				end
			 end
		end
		
		if data.targetChosen:collidesMap(data.targetChosen.x, data.targetChosen.y + 2) and data.plummet then
			local damager = parent:fireExplosion(self.x, self.y, 3, 3, 2.5, sprSparks, nil)
			damager:set("skin_newDamager", 1)
			damager:set("direction", parent:getFacingDirection())
			damager:set("stun",2)
			if onScreen(self) then
				misc.shakeScreen(5)
				Sound.find("Smite"):play()
			end
			
			ParticleType.find("Rubble1"):burst("middle", self.x-32+math.random(64), self.y+3, 4)
			ParticleType.find("Rubble2"):burst("middle", self.x-32+math.random(64), self.y+3, 3)
			
			self:destroy()
		end	
	end
	
	if data.life > 0 then
		data.life = data.life-1
	end 
	if data.life <=0 or not data.targetChosen or  not data.targetChosen:isValid() then
			self:destroy()
	end
	
end)

Brawler:addCallback("step", function(player)
	local playerData = player:getData()
	local playerAc = player:getAccessor()
	
	if playerData.grabbing then
		if playerData.grabbing and playerData.grabVictim:isValid() then
			playerData.grabVictim.x = player.x+(playerData.xx*player.xscale)
			playerData.grabVictim.y = player.y+playerData.yy
			playerData.grabVictim:set("pVspeed", player:get("pVspeed"))
		else
			playerData.grabbing = false
		end
		
	end

	if playerData.lastGrabbing ~= playerData.grabbing then
		if playerData.grabbing then
			player:setAnimation("idle", player:getAnimation("idle_2"))
			player:setAnimation("walk", player:getAnimation("walk_2"))
			player:setAnimation("jump", player:getAnimation("jump_2"))
			playerAc.canrope = 0
			
			player:setSkill(1, "Metalcracker","Rapidly strike an enemy with your knee, dealing 150% damage.",
			sprSkills, 5, 25)
				
			player:setSkill(2, "Skybound Fling","Toss an enemy upwards, dealing 250% damage and stunning enemies.",
			sprSkills, 6, 3 * 60)
				
			player:setSkill(3, "Tectonic Suplex"," Suplex an enemy, slamming down for up to 1500% damage, based on fall speed.",
			sprSkills, 7, 6 * 60)
				
			player:setSkill(4, "Scatter Toss","If grounded, grind an enemy across the floor and toss them forwards for up to 300% damage. \nIf aerial, toss enemy down for 250% damage, stunning in a large radius.",
			sprSkills, 8, 5* 60)
			
		else
			player:setSkill(1, "Wave Pummel","Punch enemies for 100% damage. \nEvery third hit knocks back enemies for 125% damage.",
			sprSkills, 1, 1)
				
			player:setSkill(2, "Blazing Uppercut","Punch upwards, taking to the air and knocking up enemies, dealing 250% damage, and becoming invincible for a short time.",
			sprSkills, 2, 3 * 60)
				
			player:setSkill(3, "Earthshatter Dive","Slam down into the ground, dealing up to 1000% damage, based on falling speed.",
			sprSkills, 3, 6 * 60)
				
			if playerAc.scepter > 0 then
				player:setSkill(4,
					"Wrath of a Raging Bear",
					"Dash forwards, grabbing onto an enemy or Boss. \nAll of your skills change function and deal increased damage if an enemy is grabbed.",
					sprSkills, 9,
					5 * 60
				)
			else
				player:setSkill(4, "Power Grapple","Dash forwards, grabbing onto an enemy. \nAll of your skills change function if an enemy is grabbed.",
				sprSkills, 4, 5* 60)
			end
			player:activateSkillCooldown(4)
			playerAc.canrope = 1
			player:setAnimation("idle", player:getAnimation("idle_1"))
			player:setAnimation("walk", player:getAnimation("walk_1"))
			player:setAnimation("jump", player:getAnimation("jump_1"))
		end
	
		playerData.lastGrabbing = playerData.grabbing
	end
	
	if playerData.grabbing == false and playerAc.canrope == 0 then
		playerAc.canrope = 1
	end
	
	if playerData.awaitingContact and playerData.awaitingContact:isValid() then
		if player:get("pVspeed") == 0 and not player:getData().xAccel then
			playerData.awaitingContact = nil
		elseif player:collidesWith(playerData.awaitingContact, player.x, player.y) then
			if onScreen(player) then
				misc.shakeScreen(2)
			end
			sfx.RiotGrenade:play(1.2)
			for i = 0, player:get("sp") do
				local bullet = player:fireExplosion(player.x + player.xscale * 10, player.y, 20 / 19, 5 / 4, 2.5)
				bullet:set("stun", 1)
				bullet:getData().pushSide = playerData.xAccel
				bullet:set("knockup", 1)
				playerData.awaitingContact = nil
				if i ~= 0 then
					bullet:set("climb", i * 8)
				end
			end
		end
	end
	if playerData.awaitingGroundImpact then
		if playerData.awaitingGroundImpact > 0 then
			player:set("invincible", math.max(player:get("invincible"), 5))
			playerData.awaitingGroundImpact = playerData.awaitingGroundImpact - 1
		end
		if playerData.midAirDamageTimer then
			if playerData.midAirDamageTimer > 0 then
				playerData.midAirDamageTimer = playerData.midAirDamageTimer - 1
			else
				playerData.midAirDamageTimer = nil
			end
		else
			local r = 25
			for _, actor in ipairs(pobj.actors:findAllRectangle(player.x - r, player.y - r, player.x + r, player.y + r)) do
				if actor:get("team") ~= player:get("team") and player:collidesWith(actor, player.x, player.y) and not actor:collidesMap(actor.x, actor.y + 1) then
					local bullet = player:fireExplosion(player.x, player.y, 27 / 19, 27 / 4, 1)
					playerData.midAirDamageTimer = 8
					bullet:getData().brawlerSoft = true
				end
			end
		end
		if player:collidesMap(player.x, player.y + 1) then
			local lastVspeed = playerData.lastVerticalSpeed or 0
			if onScreen(player) then
				misc.shakeScreen(3 + lastVspeed)
			end
			
			if not playerData.grabbing then
				local mult = lastVspeed * 0.5
				for i = 0, player:get("sp") do
					local bullet = player:fireExplosion(player.x, player.y, 30 / 19, 5 / 4, math.min(1 + mult, 10))
					bullet:set("stun", 1)
					bullet:set("knockup", mult)
					bullet:set("knockback", mult)
					if i ~= 0 then
						bullet:set("climb", i * 8)
					end
				end	
			else
			
				local mult = lastVspeed *0.5
				for i = 0, player:get("sp") do
					local bullet = player:fireExplosion(player.x, player.y, 5, 3, math.min(1 + mult, 15))
					bullet:set("stun", 0.25)
					bullet:set("knockup", mult)
					bullet:set("knockback", mult)
					if i ~= 0 then
						bullet:set("climb", i * 8)
					end
				end	
				
				local flash = obj.EfSparks:create(player.x, player.y+4)
				flash.sprite = sprBrawlerSlam
				flash.xscale = 1
				flash.yscale = 1
				
				for i = 1, 200 do
					if playerData.grabbing and playerData.grabVictim:isValid() then
						if playerData.grabVictim:collidesMap(playerData.grabVictim.x, playerData.grabVictim.y) then
							if not playerData.grabVictim:collidesMap(playerData.grabVictim.x, playerData.grabVictim.y + 2) then
								playerData.grabVictim.y = playerData.grabVictim.y + 2
							elseif not playerData.grabVictim:collidesMap(playerData.grabVictim.x + 5, playerData.grabVictim.y) then
								playerData.grabVictim.x = playerData.grabVictim.x + 5
							elseif not playerData.grabVictim:collidesMap(playerData.grabVictim.x - 5, playerData.grabVictim.y) then
								playerData.grabVictim.x = playerData.grabVictim.x - 5
							else
								playerData.grabVictim.y = playerData.grabVictim.y - 1
							end
						else
							break
						end
					end
				end
				
				if playerData.grabbing and playerData.grabVictim:isValid() then
					playerData.grabVictim:getData().tossDirY = -1
					playerData.grabVictim:applyBuff(buff.brawlerToss, 30)
					playerData.grabVictim.angle = 0
					playerData.grabVictim:getData().brawlerGrapple = nil
				end
				
				
				playerData.grabVictim = -4
				playerData.grabbing = false
				
				ParticleType.find("Rubble1"):burst("middle", player.x-32+math.random(64), player.y+3, 2)
				ParticleType.find("Rubble2"):burst("middle", player.x-32+math.random(64), player.y+3, 1)
			end
			
			ParticleType.find("Rubble1"):burst("middle", player.x-32+math.random(64), player.y+3, 2)
			ParticleType.find("Rubble2"):burst("middle", player.x-32+math.random(64), player.y+3, 1)
			
			playerData.awaitingGroundImpact = nil
			sfx.RiotGrenade:play(0.9)
			player.subimage = 5
			player:set("pVspeed", -2)
		end
		playerData.lastVerticalSpeed = player:get("pVspeed")
	end

	if playerData.z_queue > 0 then
		playerData.z_queue = playerData.z_queue -1
		playerAc.force_z = 1
	else
		if not playerData.grabbing then
			playerData.punch = 0
		end
	end
	
	if playerData.grabbing and playerAc.free == 0 and playerAc.scepter > 0 then
		par.BrawlDust:burst("middle", player.x-8+math.random(16), player.y+4, 1)
	end
end)

Brawler:addCallback("useSkill", function(player, skill)
	local playerAc = player:getAccessor()
	local playerData = player:getData()
	
		if player:get("activity") == 0 then 
		
		local cd = true					
		if skill == 1 then
			if playerData.grabbing == false then
				playerAc.canrope = 1
				if playerData.punch == 0 then
					player:survivorActivityState(1.1, player:getAnimation("shoot1_1"), 0.20, true, true)
				elseif playerData.punch == 1 then
					player:survivorActivityState(1.1, player:getAnimation("shoot1_2"), 0.20, true, true)
					player:setAlarm(2, 0)
				elseif playerData.punch == 2 then
					player:getData().skillCont = nil
					player:survivorActivityState(1.1, player:getAnimation("shoot1_3"), 0.20, true, true)
				end
			else
				player:survivorActivityState(1.2, player:getAnimation("shoot1_4"), 0.20, true, true)
			end
			
			playerAc.z_released = 0
			playerAc.activity_var1 = 0
			player:getData().act = 0
			
		elseif skill == 2 then
			playerAc.activity_var1 = 0
			if playerData.grabbing == false then
				playerAc.canrope = 1
				player:survivorActivityState(2.1, player:getAnimation("shoot2_1"), 0.20, true, true)
				playerData.punch = 0
			else
				player:survivorActivityState(2.2, player:getAnimation("shoot2_2"), 0.20, true, true)
			end
			
		elseif skill == 3 then
			if playerData.grabbing == false then
				player:survivorActivityState(3.1, player:getAnimation("shoot3_1"), 0.25, false, false)
			else
				player:survivorActivityState(3.2, player:getAnimation("shoot3_2"), 0.25, false, false)
			end
			
		elseif skill == 4 then
		
			if playerData.grabbing then
				if playerAc.free == 0 then
					player:survivorActivityState(4.2, player:getAnimation("shoot4_2"), 0.25, true, true)
				else
					player:survivorActivityState(4.3, player:getAnimation("shoot4_3"), 0.25, true, true)
				end
				playerAc.activity_var1 = 0
				player:getData().act = 0
			else
				playerAc.canrope = 1
				playerData.xx = 12
				playerData.yy = -12
				player:survivorActivityState(4.1, player:getAnimation("shoot4_1"), 0.25, true, false)
				end
		end
			
		if cd then
			player:activateSkillCooldown(skill)
		end	
	end

end)

Brawler:addCallback("onSkill", function(player, skill, relevantFrame)
	local playerAc = player:getAccessor()
	local playerData = player:getData()
	
	if skill == 1.1 and not player:getData().skin_skill1Override then
		if syncControlRelease(player, "ability1") then
				playerAc.z_released = 1
		end
		
		if math.floor(player.subimage) == 2 and player:getData().act == 0  and playerData.punch < 2 then
			player:getData().act = 1
			sfx.JanitorShoot1_2:play(1.2, 0.7)
			player:getData().skillCont = true
			player:setAlarm(2, 0)
			if not player:survivorFireHeavenCracker(1) then
				for i = 0, playerAc.sp do
					local bullet = player:fireExplosion(player.x + player.xscale * 10, player.y, 1.5, 2, 1, nil, sprSparks1)
					if i ~= 0 then
						bullet:set("climb", i * 8)
					end
				end
			end
			
			if onScreen(player) then
				misc.shakeScreen(1)
			end
		end
		
		if math.floor(player.subimage) == 3 and player:getData().act == 0  and playerData.punch >= 2 then
			player:getData().act = 1
			sfx.JanitorShoot1_2:play(1, 1.2)
			
			if not player:survivorFireHeavenCracker(1) then
				for i = 0, playerAc.sp do
					local bullet = player:fireExplosion(player.x + player.xscale * 15, player.y-5, 1.5, 3, 1.25, nil, sprSparks1)
					if i ~= 0 then
						bullet:set("climb", i * 8)
					end
					bullet:set("knockback", 6)
					bullet:set("knockback_direction",player.xscale)
				end
			end
			
			if onScreen(player) then
				misc.shakeScreen(2)

			end
		end
		
		
		if math.floor(player.subimage) > 2 then 
				if ((playerAc.z_skill > 0 and playerAc.z_released > 0) or playerAc.force_z > 0) and player:getData().punch < 2  and player:getData().skillCont then
					
					playerAc.activity = 0
					playerAc.activity_type = 0
					
					playerData.z_queue = 20
									player:getData().punch = player:getData().punch+1
					if net.host then
						syncInstanceVar:sendAsHost(net.ALL, nil, player:getNetIdentity(), "activity", playerAc.activity)
						syncInstanceVar:sendAsHost(net.ALL, nil, player:getNetIdentity(), "activity_type", playerAc.activity_type)
						syncInstanceData:sendAsHost(net.ALL, nil, player:getNetIdentity(), "punch", player:getData().punch)
						syncInstanceData:sendAsHost(net.ALL, nil, player:getNetIdentity(), "z_queue", player:getData().z_queue)
					else
						hostSyncInstanceVar:sendAsClient(player:getNetIdentity(), "activity", playerAc.activity)
						hostSyncInstanceVar:sendAsClient(player:getNetIdentity(), "activity_type", playerAc.activity_type)
						hostSyncInstanceData:sendAsClient(player:getNetIdentity(), "punch", player:getData().punch)
						hostSyncInstanceData:sendAsClient(player:getNetIdentity(), "z_queue", player:getData().z_queue)
					end
				end
		end
		
		if math.floor(player.subimage) == 8 and player:getData().punch >= 2 then
			player:getData().punch = 0
			playerData.z_queue = 0
		end
	
	elseif skill == 1.2 and not player:getData().skin_skill1Override then
		if syncControlRelease(player, "ability1") then
				playerAc.z_released = 1
		end
	
		if math.floor(player.subimage) == 2 and player:getData().act == 0 then
			player:getData().act = 1
			
			sfx.PodHit:play(1.2, 0.7)
			
			player:getData().punch = player:getData().punch+1
			
			local eX = player.x
			local eY = player.y
			
			if playerData.grabbing and playerData.grabVictim:isValid() then
				eX = playerData.grabVictim.x
				eY =  playerData.grabVictim.y
			end
			
			if not player:survivorFireHeavenCracker(1) then
				for i = 0, playerAc.sp do
					local bullet = player:fireExplosion(eX, eY, 0.5, 0.5, 1, nil, sprSparks1)
					if i ~= 0 then
						bullet:set("climb", i * 8)
					end
					if playerData.punch < 3 then
						bullet:set("stun", 0.5)
						playerData.grabVictim:set("activity", 52)
					end
					
				end
			end
			
			if onScreen(player) then
				misc.shakeScreen(1)
			end
		end
		
		if playerData.grabbing == false then
			player.subimage = 0
		end

		if math.floor(player.subimage) > 3 then 
				if ((playerAc.z_skill > 0 and playerAc.z_released > 0) or playerAc.force_z > 0) and playerData.grabbing == true then
				
					playerAc.activity = 0
					playerAc.activity_type = 0
					
					playerData.z_queue = 20
					
					player:getData().punch = player:getData().punch+1
									
					if net.host then
						syncInstanceVar:sendAsHost(net.ALL, nil, player:getNetIdentity(), "activity", playerAc.activity)
						syncInstanceVar:sendAsHost(net.ALL, nil, player:getNetIdentity(), "activity_type", playerAc.activity_type)
						syncInstanceData:sendAsHost(net.ALL, nil, player:getNetIdentity(), "punch", player:getData().punch)
						syncInstanceData:sendAsHost(net.ALL, nil, player:getNetIdentity(), "z_queue", player:getData().z_queue)
					else
						hostSyncInstanceVar:sendAsClient(player:getNetIdentity(), "activity", playerAc.activity)
						hostSyncInstanceVar:sendAsClient(player:getNetIdentity(), "activity_type", playerAc.activity_type)
						hostSyncInstanceData:sendAsClient(player:getNetIdentity(), "punch", player:getData().punch)
						hostSyncInstanceData:sendAsClient(player:getNetIdentity(), "z_queue", player:getData().z_queue)
					end
				end
		end
	
	elseif skill == 2.1 and not player:getData().skin_skill2Override then
		if relevantFrame == 2 and playerAc.activity_var1 == 0 then
			playerAc.invincible = 60
			playerAc.activity_var1 = 1
			sfx.JanitorShoot1_2:play(1, 1.6)
			playerAc.pVspeed = -5
			for i = 0, playerAc.sp do
					local bullet = player:fireExplosion(player.x, player.y-30, 1, 8, 2.5, nil, sprSparks1)
					if i ~= 0 then
						bullet:set("climb", i * 8)
					end
					bullet:set("knockup", 5)
				end		
		end
	elseif skill == 2.2 and not player:getData().skin_skill2Override then	
	
	if relevantFrame == 1  then 
			if playerAc.activity_var1 == 0 then
			
				local eX = player.x
				local eY = player.y
				
				if playerData.grabbing and playerData.grabVictim:isValid() then
					playerData.grabVictim.x = eX
					playerData.grabVictim.y = eY
				end
				
				for i = 0, playerAc.sp do
					local bullet = player:fireExplosion(eX, eY, 2, 3, 2.5, nil, sprSparks1)
					if i ~= 0 then
						bullet:set("climb", i * 8)
					end
					bullet:set("stun", 1)
					bullet:set("knockback", 5)
				end
			
				playerData.xx = 0 playerData.yy = -6
				
				playerAc.activity_var1 = 1
				player:setAlarm(3, 15)
				for i = 1, 200 do
					if playerData.grabbing and playerData.grabVictim:isValid() then
						if playerData.grabVictim:collidesMap(playerData.grabVictim.x, playerData.grabVictim.y) then
							if not playerData.grabVictim:collidesMap(playerData.grabVictim.x, playerData.grabVictim.y + 2) then
								playerData.grabVictim.y = playerData.grabVictim.y + 2
							elseif not playerData.grabVictim:collidesMap(playerData.grabVictim.x + 5, playerData.grabVictim.y) then
								playerData.grabVictim.x = playerData.grabVictim.x + 5
							elseif not playerData.grabVictim:collidesMap(playerData.grabVictim.x - 5, playerData.grabVictim.y) then
								playerData.grabVictim.x = playerData.grabVictim.x - 5
							else
								playerData.grabVictim.y = playerData.grabVictim.y - 1
							end
						else
							break
						end
					end
				end
				
				if playerData.grabbing and playerData.grabVictim:isValid() then
					playerData.grabVictim:getData().tossDirY = -1
					
					
					playerData.grabVictim:applyBuff(buff.brawlerToss,65)
					
					local bullet = objBrawlerTag:create(playerData.grabVictim.x, playerData.grabVictim.y)
						bullet:getData().parent = player
						bullet:getData().targetChosen = playerData.grabVictim
						bullet.sprite = playerData.grabVictim.sprite
						bullet.mask = playerData.grabVictim.mask
					playerData.grabVictim:getData().brawlerGrapple = nil
				end
				playerData.grabVictim = -4
				playerData.grabbing = false
			end
		end
	
	
	elseif skill == 3.1 and not player:getData().skin_skill3Override then
				-- Dive Drop
		
		playerAc.pHspeed = math.approach(playerAc.pHspeed, 0, 0.025)
		if playerAc.moveRight == 1 then
			playerAc.pHspeed = playerAc.pHmax
		elseif playerAc.moveLeft == 1 then
			playerAc.pHspeed = -playerAc.pHmax
		end
		
		if relevantFrame == 1 then
			player:set("pVspeed", math.min(player:get("pVspeed") -3, -2))
		end
		if playerAc.pVspeed > 0 and playerAc.pVspeed < 4 then
			playerAc.pVspeed = 6
		end
		if relevantFrame == 4 then
			player:getData().awaitingGroundImpact = 300
			--[[if not player:getData()._ogJumpBk then
				player:getData()._ogJumpBk = player:getAnimation("jump")
			end
			player:setAnimation("jump", player:getAnimation("shoot4_2"))]]
		end
		
		if player.subimage > 4 and player:getData().awaitingGroundImpact then
			player.subimage = 4
		end

	elseif skill == 3.2 and not player:getData().skin_skill3Override then
				-- Dive Drop
		
		playerAc.pHspeed = math.approach(playerAc.pHspeed, 0, 0.025)
		if playerAc.moveRight == 1 then
			playerAc.pHspeed = playerAc.pHmax
		elseif playerAc.moveLeft == 1 then
			playerAc.pHspeed = -playerAc.pHmax
		end
		
		if relevantFrame == 1 then
			playerData.xx = 0 playerData.yy = -16
			player:set("pVspeed", math.min(player:get("pVspeed") -4, -3))
		end
		if playerAc.pVspeed > 0 and playerAc.pVspeed < 4 then
			playerAc.pVspeed = 6
		end
		
		if relevantFrame == 2 then
			playerData.xx = -8 playerData.yy = -6
			if playerData.grabbing and playerData.grabVictim:isValid() then
				playerData.grabVictim.angle = 90
			end
		end
		
		if relevantFrame == 3 then
			playerData.xx = -4 playerData.yy = -14
		end
		
		if relevantFrame == 3 then
			playerData.xx = 0 playerData.yy = 8
			if playerData.grabbing and playerData.grabVictim:isValid() then
				playerData.grabVictim.angle = 180
			end
		end
		
		if relevantFrame == 4 then
			player:getData().awaitingGroundImpact = 300
			--[[if not player:getData()._ogJumpBk then
				player:getData()._ogJumpBk = player:getAnimation("jump")
			end
			player:setAnimation("jump", player:getAnimation("shoot4_2"))]]
		end
		
		if player.subimage > 4 and player:getData().awaitingGroundImpact then
			player.subimage = 4
		end
		
	elseif skill == 4.1 and not player:getData().skin_skill4Override then
		if  not playerData.grabbing then
			if playerAc.invincible < 30 then
			playerAc.invincible = 30
		end
			if math.floor(player.subimage) > 1 then
				playerAc.pHspeed = (playerAc.pHmax*4*player.xscale)/(player.subimage/3)
			end
			
			for _, actor in ipairs(pobj.actors:findAllLine(player.x, player.y-4, player.x + 4 * player.xscale,player.y-4)) do
				if actor:get("team") ~= playerAc.team and not actor:getData().brawlerGrapple and not grappleBlacklist[actor:getObject()] and ((playerAc.scepter < 1 and not grappleBlacklistUnSceptered [actor:getObject()]) or playerAc.scepter >=1) then
					playerAc.canrope = 0
					player.subimage = 0
					playerData.grabVictim = actor
					playerData.grabbing = true
					actor:set("pVspeed", -2)
					actor:getData().brawlerGrapple = true
					player:setAlarm(5, 30)
					playerData.punch = 0
				end
			end
		end
	
	elseif skill == 4.2 and not player:getData().skin_skill4Override then
		if relevantFrame == 1  then playerData.xx = -12 end
		if relevantFrame == 2  then playerData.xx = -12 playerData.yy = 0 end
		if relevantFrame ==1 then
 			playerAc.invincible = 30
		end
		if relevantFrame == 3 and playerData.grabbing and playerData.grabVictim:isValid() then 
			playerData.xx = 0 playerData.yy = 0 
			if player:getData().act == 0 then
				sfx.PodHit:play(1.2, 0.8)
				ParticleType.find("spark"):burst("middle", player.x+(27*(player.xscale)), player.y+5, 2)
				 player:getData().act = 1
				local bullet = player:fireExplosion(playerData.grabVictim.x, playerData.grabVictim.y, 1, 1, 0.5, nil, sprSparks1)
				bullet:getData().brawlerSoft = true
			end
		end
		
		if relevantFrame == 4 and playerData.grabbing and playerData.grabVictim:isValid() then 
			playerData.xx = 4 playerData.yy = 0 
			if player:getData().act == 1 then
				sfx.PodHit:play(1.2, 0.8)
				ParticleType.find("spark"):burst("middle", player.x+(27*(player.xscale)), player.y+5, 2)
				player:getData().act = 2
				local bullet = player:fireExplosion(playerData.grabVictim.x,playerData.grabVictim.y, 1, 1, 0.5, nil, sprSparks1)
				bullet:getData().brawlerSoft = true
			end
		end
		
		if relevantFrame == 5 then 
			if player:getData().act == 2 then
				player:getData().act = 3
				sfx.PodHit:play(1.2, 1.2)
				ParticleType.find("spark"):burst("middle", player.x+(27*(player.xscale)), player.y+5, 3)
				
				if not playerData.grabRock then
					
					for i = 1, 200 do
						if playerData.grabbing and playerData.grabVictim:isValid() then
							
							if playerData.grabVictim:collidesMap(playerData.grabVictim.x, playerData.grabVictim.y) then
								if not playerData.grabVictim:collidesMap(playerData.grabVictim.x, playerData.grabVictim.y + 2) then
									playerData.grabVictim.y = playerData.grabVictim.y + 2
								elseif not playerData.grabVictim:collidesMap(playerData.grabVictim.x + 5, playerData.grabVictim.y) then
									playerData.grabVictim.x = playerData.grabVictim.x + 5
								elseif not playerData.grabVictim:collidesMap(playerData.grabVictim.x - 5, playerData.grabVictim.y) then
									playerData.grabVictim.x = playerData.grabVictim.x - 5
								else
									playerData.grabVictim.y = playerData.grabVictim.y - 1
								end
							else
								break
							end
						end
					end
					
					if playerData.grabbing and playerData.grabVictim:isValid() then
						for i = 0, playerAc.sp do
							local bullet = player:fireExplosion(playerData.grabVictim.x, playerData.grabVictim.y, 1 ,1 , 1.5, nil, sprSparks1)
								if i ~= 0 then
									bullet:set("climb", i * 8)
								end
						end
					end
					
					if playerData.grabbing and playerData.grabVictim:isValid() then
						playerData.grabVictim:getData().tossDirX = player.xscale
						playerData.grabVictim:applyBuff(buff.brawlerToss, 40)
						playerData.grabVictim:set("pVspeed",-2)
					local bullet = objBrawlerTag:create(playerData.grabVictim.x, playerData.grabVictim.y)
							bullet:getData().parent = player
							bullet:getData().targetChosen = playerData.grabVictim
							bullet.sprite = playerData.grabVictim.sprite
							bullet.mask = playerData.grabVictim.mask
							
						playerData.grabVictim:getData().brawlerGrapple = nil
					end
				end
				playerData.grabVictim = -4
				playerData.grabbing = false
				
			end
		end
	
	
	elseif skill == 4.3 and not player:getData().skin_skill4Override then
		if relevantFrame == 1  then playerData.xx = 4 playerData.yy = -16 end
		if relevantFrame == 2  then playerData.xx = 3 playerData.yy = -17 end
		
		if relevantFrame == 3  then 
			if player:getData().act == 0 then
				player:getData().act = 1
				
				for i = 1, 200 do
					if playerData.grabbing and playerData.grabVictim:isValid() then
						if playerData.grabVictim:collidesMap(playerData.grabVictim.x, playerData.grabVictim.y) then
							if not playerData.grabVictim:collidesMap(playerData.grabVictim.x, playerData.grabVictim.y + 2) then
								playerData.grabVictim.y = playerData.grabVictim.y + 2
							elseif not playerData.grabVictim:collidesMap(playerData.grabVictim.x + 5, playerData.grabVictim.y) then
								playerData.grabVictim.x = playerData.grabVictim.x + 5
							elseif not playerData.grabVictim:collidesMap(playerData.grabVictim.x - 5, playerData.grabVictim.y) then
								playerData.grabVictim.x = playerData.grabVictim.x - 5
							else
								playerData.grabVictim.y = playerData.grabVictim.y - 1
							end
						else
							break
						end
					end
				end
				
				player:set("pVspeed", -5)
				
				if playerData.grabbing and playerData.grabVictim:isValid() then
					playerData.grabVictim:getData().tossDirY = 1
					playerData.grabVictim:applyBuff(buff.brawlerToss, 30)
					
					local bullet = objBrawlerTag:create(playerData.grabVictim.x, playerData.grabVictim.y)
						bullet:getData().parent = player
						bullet:getData().targetChosen = playerData.grabVictim
						bullet.sprite = playerData.grabVictim.sprite
						bullet.mask = playerData.grabVictim.mask
						bullet:getData().plummet = true
				end
				playerData.grabVictim:getData().brawlerGrapple = nil
				
				playerData.grabVictim = -4
				playerData.grabbing = false
			end
		end
	end
	
end)

sur.Brawler = Brawler