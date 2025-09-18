CAVE={}

-- custom arguments for actor locations
S_T = SCREEN_TOP
S_L = SCREEN_LEFT
S_R = SCREEN_RIGHT
S_B = SCREEN_BOTTOM
S_W = SCREEN_WIDTH
S_H = SCREEN_HEIGHT
S_CX = SCREEN_CENTER_X
S_CY = SCREEN_CENTER_Y

local PBMLocation = "/"..THEME:GetCurrentThemeDirectory().."/pbm"

-- Quote's Walking animation set
QuoteAnim = {
	Left = {
		Walk = {
			{Frame=1, Delay=0.15},
			{Frame=0, Delay=0.15},
			{Frame=2, Delay=0.15},
			{Frame=0, Delay=0.15},
		},

		Still = { {Frame=0, Delay=1}, },
		Falling = { {Frame=6, Delay=1}, },
		Fallen = { {Frame=9, Delay=1}, },
		Enter = { {Frame=7, Delay=1}, },
	},
	Right = {
		Walk = {
			{Frame=11, Delay=0.15},
			{Frame=10, Delay=0.15},
			{Frame=12, Delay=0.15},
			{Frame=10, Delay=0.15},
		},

		Still = { {Frame=10, Delay=1}, },
		Falling = { {Frame=16, Delay=1}, },
		Fallen = { {Frame=19, Delay=1}, },
		Enter = { {Frame=17, Delay=1}, },
	},
}

function Actor:Pix() self:SetTextureFiltering(false) return self end
function Actor:Plc(st,ha,xp,yp) self:setstate(st):halign(ha):xy(xp,yp) return self end

function CAVE:FinishScreen(newscreen)
	assert(SCREENMAN:GetTopScreen():SetNextScreenName( newscreen ):StartTransitioningScreen("SM_GoToNextScreen"), 
		"No screen was added or is invalid! canceling action.")
end

function CAVE:ExitConfirmation(screenname)
	SCREENMAN:GetTopScreen():SetPrevScreenName( screenname ):Cancel();
end

function GenerateBackground(background_name)

local function BGCut( cropval, vel )
	local Gen = Def.Sprite{
		Texture=PBMLocation.."/"..background_name;
		OnCommand=function(self)
			self:Center():zoom(2):Pix()
			:customtexturerect(0,0,3,1):zoomx(6):texcoordvelocity(vel,0):croptop(cropval)
		end;
	};

	return Gen;
end

	local Total = Def.ActorFrame{
		Def.Sprite{ Texture=PBMLocation.."/"..background_name;
			OnCommand=function(self) self:Center():cropright(0.4):cropleft(0.4):zoomto(SCREEN_WIDTH*20,SCREEN_HEIGHT):Pix() end;
		};
		Def.Sprite{ Texture=PBMLocation.."/"..background_name;
			OnCommand=function(self) self:Center():zoom(2):Pix() end;
		};
		BGCut( 0.343, 0.8 );
		BGCut( 0.51, 0.6 );
		BGCut( 0.61, 0.5 );
		BGCut( 0.73, 0.4 );			
	};
	return Total
end

-- The text box loader
-- Originally from my Ikachan theme
-- Will look for text, and the position for x and y.
function CAVE:ShowBox(text, xpos, ypos, CharTile, hibernateamm)

	local tx_amm=string.len(text);
	local CTON = ( ( tx_amm*0.5 )/(tx_amm*0.05) );
	local TXConv = scale( CTON, 1, 30, 1, 2 );

	local TextBox = Def.ActorFrame{
		InitCommand=function(self) self:xy( xpos or 0, ypos or 0 ):hibernate( hibernateamm or 0 ) end;
		
		-- Need to figure out how to make loading work here instead of LoadActor
		LoadActor( THEME:GetPathG("","WideInterpreter"), {File="TextBox", TileAmmount=6} )..{
			OnCommand=function(self) self:zoom(2) end;
		};

		Def.Sprite{ Texture=THEME:GetPathG("","Face"); Name="CharFace";
			OnCommand=function(self)
				self:zoom(2.3):Pix():xy(-180,56):pause()
				:setstate(CharTile or 0)
				:cropright(1):linear(0.15):cropright(0)
			end;
			TEXTBOXRestartTextBoxMessageCommand=function(self)
				self:finishtweening():cropright(1):linear( 0.15 ):cropright(0)
			end;
		};

		LoadFont("Common Normal")..{ Text=text; Name="TextBox";
		OnCommand=function(self)
			self:xy(-110,15):Pix():align(0,0):zoom(0.8):vertspacing(8)
			:wrapwidthpixels(380):cropright(1):linear( TXConv ):cropright(0)
		end;
		TEXTBOXRestartTextBoxMessageCommand=function(self)
			self:finishtweening():cropright(1):linear( TXConv ):cropright(0)
		end;
		};

		Def.Quad{
		OnCommand=function(self)
			self:zoom(10):xy(210,90):diffuseblink()
			:diffusealpha(0):sleep( TXConv ):diffusealpha(1)
		end;
		TEXTBOXRestartTextBoxMessageCommand=function(self)
			self:finishtweening():diffusealpha(0):sleep( TXConv ):diffusealpha(1)
		end;
		};
		
		Def.Sound{ File=THEME:GetPathS("","Msg_Curr");
			OnCommand=function(self) self:queuecommand("StartSound") end;
			TEXTBOXRestartTextBoxMessageCommand=function(self) self:finishtweening():stop():queuecommand("StartSound") end;
			StartSoundCommand=function(self) self:play():sleep(TXConv+0.2):queuecommand("StopSound") end;
			StopSoundCommand=function(self) self:stop() end;
		};
	};

	return TextBox;
end

function CAVE:GenChoice(text, xpos, ypos)

	local TextBox = Def.ActorFrame{
		OnCommand=function(self) self:xy( xpos or 0, ypos or 0 ) end;
		LoadFont("Common Normal")..{ Text=text; OnCommand=function(self) self:Pix():zoom(0.8):shadowlength(2) end; };
	};

	return TextBox;
end

-- Credits Text
CAVE.Credits = {
	Prog = "Jose_Varela",
	OGWork = "Pixel (Daisuke Amaya)",
	Thanks = {
		"UKSRT Discord",
		"Universo Rockman Amino", -- sup ma dudes
	},
}

function CAVE:GenSpecialThanks()
	local ComString = ""
	for i=1,#CAVE.Credits["Thanks"] do
		ComString = ComString .. CAVE.Credits["Thanks"][i].."\n"
	end

	return ComString
end