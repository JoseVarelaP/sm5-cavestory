return Def.ActorFrame{
	Def.ActorFrame {
	Def.Quad {
		InitCommand=function(self) self:zoomto(S_w,30):align(0,0):diffuse(Color.Black):diffusealpha(0)
		end;
		OnCommand=function(self) self:finishtweening():diffusealpha(0.85) end;
		OffCommand=function(self) self:sleep(3):diffusealpha(0) end;
	};
	Def.BitmapText{
		Font="Common Normal";
		Name="Text";
		InitCommand=function(self)
		self:maxwidth(750):align(0,0)
		:xy(S_L+10,S_T+10):diffusealpha(0)
		end;
		OnCommand=function(self) self:finishtweening():diffusealpha(1):zoom(0.5) end;
		OffCommand=function(self) self:sleep(3):diffusealpha(0) end;
	};
	SystemMessageMessageCommand=function(self, params)
		self:GetChild("Text"):settext( params.Message );
		self:playcommand( "On" );
		if params.NoAnimate then
			self:finishtweening();
		end
		self:playcommand( "Off" );
	end;
	HideSystemMessageMessageCommand=function(self) self:finishtweening() end;
	};
};