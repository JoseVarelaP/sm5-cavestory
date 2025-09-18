--[[
	Dialog Test Example
	This is to demonstrate the new Dialog system, which is a massive improvement over the original OITG version.
	Features:
	- Input!
	- No more self-automatic text boxes
	- Dynamic text with conditionals
	- Automatic exiting via ending of available text strings
	( This is called via the Cancel() MessageCommand. )

]]

------- Globals -----
local HasEnteredTutorial = false;
local CurrentChoice = 1;
local TutorialEvent = 0;
local CurrentTextString = 1;
local FirstTimeHere = false;
local BGToload = "bkLight";
local DebugMode = true;
------- Globals -----

-- This is the fallback text, essencially what will play no matter what.
local TextToPlay = { {3,"Hey, is this your first time in here?"}, };

--------------------------------------------------------
-- Text Bank functions
--------------------------------------------------------
-- Conditional text
-- Allows for 2 different types of text depending on a condition.
local function ConText( condition, tile1, text1, tile2, text2 )
	if condition then table.insert( TextToPlay, {tile1 or 0, text1 or "none" } )
	else table.insert( TextToPlay, {tile2 or 0, text2 or "none" } )
	end
end

--------------------------------------------------------
-- Text Bank
--------------------------------------------------------

local function TAdd( Tile, Text )
	table.insert( TextToPlay, {Tile or 0,Text or "none"} )
end

-- Ending bit of dialog
local function DialogEnd()
	TAdd( 01,"Anyways, we hope this gave you an idea of how the system works." );
	TAdd( 01,"You'll now be sent to the Main menu, so I hope you don't mind." );
end


-- Introduction.
-- Main bit of text. Includes example of the conditional text
local function DialogIntroduction()
	ConText( (CurrentChoice == 2),
		3,"Anyways, welcome to the theme's Dialog system demonstration!",
		2,"Well, welcome to the theme's Dialog system demonstration."
	)
	TAdd( 01,"As you might've noticed, this is for dialog, and the system for it is way cleaner than the one from ITG." );
	TAdd( 15,"Oh come on, stop mentioning about that, it was my part!" );
	TAdd( 16,"Anyways, as she mentioned, now the entire dialog system is just about 60 lines of code!" );
	TAdd( 02,"55 lines. Counting spaces." );
	TAdd( 26,"Yeah... No need to be specific about it." );
	TAdd( 15,"Comparing that to the old OITG version, it is quite an improvement. Just looking at the old code makes me sick..." );
	TAdd( 16,"Even the sound fits perfectly during the text! Now the text can be different sizes, and the audio will fit accordingly!" );
	TAdd( 16,"By the way, check out that background, it's called '"..BGToload.."'.\nPretty cool, huh?" );
	TAdd( 15,"It's a single image, but separated into 6 layers of images. 2 of which just fill the background." );
	TAdd( 02,"The creator is still figuring out how to deal with the stripped lines at the left side. I'm unsure as to why." );
	TAdd( 02,"It only happens on bkMoon though..." );
	-- Done explaining, time to say goodbye.
	DialogEnd()
end

-- Welcome text.
-- Occurs if the player selects yes
local function AddWelcomeText()
	TAdd( 01,"Well why didn't you say so? I'm Sue, one of the members of the Mimiga Village... Well, sorta." );
	TAdd( 02,"I'm not actually a Mimiga, but I was transformed into one... It's a long story to explain..." );
	TAdd( 01,"I don't wanna bore you with it, since this is not really a good time to talk about it." );
	-- Done with the welcome, go to introduction.
	DialogIntroduction()
end

local t = Def.ActorFrame{};

--------------------------------------------------------
-- Background
--------------------------------------------------------
t[#t+1] = GenerateBackground( BGToload );

--------------------------------------------------------
-- Check functions
--------------------------------------------------------
local function DetermineChoiceAction()
	if CurrentChoice == 1 then SCREENMAN:GetTopScreen():Cancel(); end
	if CurrentChoice == 2 then
		HasEnteredTutorial = true
		MESSAGEMAN:Broadcast("HideChoices")
		MESSAGEMAN:Broadcast("UpdateTextBox")
	end
end;

local function CheckForEnd()
	if TutorialEvent > 1 and TutorialEvent == #TextToPlay-1 then
		CAVE:FinishScreen( Branch.ToTitle() )
	else
		TutorialEvent = TutorialEvent + 1
		MESSAGEMAN:Broadcast("UpdateTextBox")
	end
end

local function TutorialBegin()
	SBank:GetChild("StartSound"):play()
	MESSAGEMAN:Broadcast("HideChoices")
	HasEnteredTutorial = true
end

local function SetChoice(n)
	if not HasEnteredTutorial then
		CurrentChoice = n
	end
end

--------------------------------------------------------
-- Input Callback
--------------------------------------------------------
local function ScrollInput(event)
	if not event.PlayerNumber then return end
	if ToEnumShortString(event.type) == "FirstPress" then
		if event.GameButton == "MenuLeft" then SetChoice(1) end
		if event.GameButton == "MenuRight" then SetChoice(2) end
		if event.GameButton == "Start" then
			if CurrentChoice == 1 then
				if not HasEnteredTutorial then
					DialogIntroduction()
					TutorialBegin()
				end
				CheckForEnd()
			end
			if CurrentChoice == 2 then
				if not HasEnteredTutorial then
					TutorialBegin()
				end
				CheckForEnd()
			end
		end
		if event.GameButton == "Back" then CAVE:ExitConfirmation(Branch.ToTitle()) end
		MESSAGEMAN:Broadcast("UpdateAllValues")
	end
end

--------------------------------------------------------
-- Additional Actors
--------------------------------------------------------

local Controller = Def.ActorFrame{
	OnCommand=function(self) MESSAGEMAN:Broadcast("UpdateAllValues") SCREENMAN:GetTopScreen():AddInputCallback(ScrollInput) end;
};

local SoundBank = Def.ActorFrame{ OnCommand=function(self) SBank = self end;
	Def.Sound{Name="StartSound",File=THEME:GetPathS("", "Common start")},
};

t[#t+1] = Controller
t[#t+1] = SoundBank

--------------------------------------------------------
-- Menu Choices
--------------------------------------------------------

t[#t+1] = CAVE:GenChoice( "No", S_CX-100, S_CY )..{
	HideChoicesMessageCommand=function(self) self:visible(false) end;
	UpdateAllValuesMessageCommand=function(self) self:diffuse(0.7,0.7,0.7,1)
	if CurrentChoice == 1 then self:diffuse(Color.White) end
	end;
};

t[#t+1] = CAVE:GenChoice( "Yes", S_CX+100, S_CY )..{
	HideChoicesMessageCommand=function(self) self:visible(false) end;
	UpdateAllValuesMessageCommand=function(self) self:diffuse(0.7,0.7,0.7,1)
	if CurrentChoice == 2 then self:diffuse(Color.White) end
	end;
};


--------------------------------------------------------
-- Dialog Box
--------------------------------------------------------
local function ReturnString() return TextToPlay[CurrentTextString][2] or "" end
local function ReturnFace() return TextToPlay[CurrentTextString][1] or 0 end

t[#t+1] = CAVE:ShowBox( ReturnString(), S_CX, S_B-140, 2 )..{
	UpdateTextBoxMessageCommand=function(self)
		if CurrentChoice == 2 and not FirstTimeHere then
			AddWelcomeText()
			FirstTimeHere = true
		end
		CurrentTextString = CurrentTextString + 1
		MESSAGEMAN:Broadcast("TEXTBOXRestartTextBox")
		self:GetChild("CharFace"):setstate( ReturnFace() )
		self:GetChild("TextBox"):settext( ReturnString() )
	end;
};



return t;