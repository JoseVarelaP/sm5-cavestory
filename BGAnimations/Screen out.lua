local t = Def.ActorFrame{}

local function SpriteLinearFramesAndEnd(NumFrames, Seconds)
	local Frames = {}
	for i = 0,NumFrames-2 do
		Frames[#Frames+1] = {
			Frame = i,
			Delay = (1/NumFrames)*Seconds
		}
	end
	Frames[#Frames+1] = {
		Frame = NumFrames-1,
		Delay = 99;
	}
	return Frames
end

for i=0,100 do
	t[#t+1] = Def.Sprite{
		Texture=THEME:GetPathG("","OutFade");
		Frames=SpriteLinearFramesAndEnd( 16, 0.2 );
		OnCommand=function(self)
		self:Pix():xy( 16*i,S_CY ):hibernate( (i/80) )
		end;
	};
end

t.OnCommand=function(self) self:sleep(0.5) end;

return t;