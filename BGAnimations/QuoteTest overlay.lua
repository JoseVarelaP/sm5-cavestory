local t = Def.ActorFrame{}

t[#t+1] = LoadActor( THEME:GetPathG("","MyChar") )..{
	InitCommand=function(self)
		self:animate(false):align(0,0.5):Center():zoom(2):Pix()
		self:SetStateProperties( QuoteAnim.Left.Still )
	end;
	StepMessageCommand=function(self, params)
		if params.PlayerNumber == PLAYER_1 then
			self:animate(true)
			self:stoptweening():linear(0.25)
			-- left
			if params.Column == 0 then
				self:SetStateProperties( QuoteAnim.Left.Walk )
				self:x( self:GetX() + (-1 * self:GetWidth() ) )
			end
			-- right
			if params.Column == 3 then
				self:SetStateProperties( QuoteAnim.Right.Walk )
				self:x( self:GetX() + self:GetWidth() )
			end
		end

		self:queuecommand("StopAnimating")
	end;
	StopAnimatingCommand=function(self)
		self:animate(false):setstate(0)
	end;
};

return t;