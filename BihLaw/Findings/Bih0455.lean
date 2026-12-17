import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0455: an appeal against an inspector's decision on administrative measures stays its execution (Zakon o inspekcijama FBiH čl. 136 st. 2, with st. 3) vs the articles under which an appeal does not stay it (čl. 121 st. 7, 122 st. 4, 127 st. 4, 155 st. 4)

Zakon o inspekcijama Federacije Bosne i Hercegovine (Službene novine Federacije BiH 73/14, with the
judgment U-1/15 of the Constitutional Court of FBiH, 19/17, applied). Rejected candidate, proved here
(MH-539).

čl. 136 st. 2: 'Žalba na rješenje inspektora o upravnim mjerama odgađa izvršenje rješenja ako ovim ili
posebnim federalnim zakonom nije drugačije određeno', extended by st. 3 to appealable conclusions. Four
articles of the same act say an appeal does not stay execution: against the on-the-spot ban on work
(čl. 121 st. 7, which cites 'rješenje iz st. 2) i 3)'; st. 3 orders nothing, so the decision is that of
st. 2), against the ban for more than two offences (čl. 122 st. 4), against the seizure of goods or
objects of an offence (čl. 127 st. 4) and against the conclusion allowing execution for security
(čl. 155 st. 4). For such a decision, under appeal, čl. 136 st. 2 read alone forbids execution and the
special article allows it (`collide`, on čl. 127 st. 4).

Settled by the express clause of čl. 136 st. 2 itself: it yields where 'ovim … zakonom' provides
otherwise, and each of the four articles is a provision of this law that does (*express*; each is also
the narrower norm, *specialis*); nothing points back (`settled` for čl. 127 st. 4, `settled_121`,
`settled_122`, `settled_155`, all from `settled_of_exempt`).

Modelling choices. The situation type is an appeal, pending, against an inspector's decision on
administrative measures (or an appealable conclusion). Conduct: whether the decision is executed while the
appeal is pending. The special articles are read as permissions to execute ('ne odgađa izvršenje').
-/

namespace BihLaw.Findings.Bih0455

/-- A pending appeal against an inspector's decision on administrative measures, or against an
appealable conclusion. -/
structure Appeal where
  /-- The decision bans work on the spot and seals the premises (čl. 121 st. 2). -/
  onSpotBan : Bool
  /-- The decision bans work for more than two offences (čl. 122 st. 1). -/
  repeatedBan : Bool
  /-- The decision seizes goods or objects of an offence (čl. 127 st. 3). -/
  seizure : Bool
  /-- The conclusion allows execution for security (čl. 155 st. 1–2). -/
  securityExecution : Bool
  deriving Repr

def ziAct : String := "Zakon o inspekcijama Federacije Bosne i Hercegovine"

def ziSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := ziAct,
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

/-- čl. 136 st. 2 and 3: "Žalba na rješenje inspektora o upravnim mjerama odgađa izvršenje rješenja ako
ovim ili posebnim federalnim zakonom nije drugačije određeno. … Odredbe st. 1), 2) i 3) ovog člana odnose
se i na zaključak inspektora protiv kojeg je dopuštena žalba."

Conditions encoded: a pending appeal against a decision on administrative measures or an appealable
conclusion (every `Appeal`). Compliant: no execution while it is pending. `yields` to provisions of this
law ('ako ovim … zakonom nije drugačije određeno'; special federal laws are outside this model). -/
def suspends : Norm Appeal Bool :=
  { source := ziSource "čl. 136 st. 2"
    enacted := 20140911
    scope := fun _ => True
    yields := fun src => src.act = ziAct
    deontic := .duty fun _ c => c = false }

/-- A provision of this act under which the appeal does not stay execution, for the appeals `p`. -/
def exempt (article : String) (p : Appeal → Prop) : Norm Appeal Bool :=
  { source := ziSource article
    enacted := 20140911
    scope := p
    deontic := .permission fun _ c => c = true }

/-- čl. 127 st. 3–4: "O oduzimanju robe ili predmeta prekršaja inspektor donosi rješenje koje se dostavlja
subjektu nadzora. Protiv rješenja o oduzimanju robe ili predmeta prekršaja dozvoljena je posebna žalba koja
ne odgađa izvršenje rješenja." Conditions encoded: the decision seizes goods or objects of an offence. -/
def seizureExecutes : Norm Appeal Bool := exempt "čl. 127 st. 4" fun s => s.seizure = true

/-- čl. 121 st. 7: "Žalba na rješenje iz st. 2) i 3) ovog člana ne odgađa izvršenje rješenja."
Conditions encoded: the on-the-spot ban of st. 2. -/
def banExecutes : Norm Appeal Bool := exempt "čl. 121 st. 7" fun s => s.onSpotBan = true

/-- čl. 122 st. 4: "Žalba na rješenje iz stava 1) ovog člana ne odgađa izvršenje rješenja."
Conditions encoded: the ban for more than two offences. -/
def repeatedExecutes : Norm Appeal Bool := exempt "čl. 122 st. 4" fun s => s.repeatedBan = true

/-- čl. 155 st. 4: "Protiv zaključka o izvršenju upravne mjere radi osiguranja može se izjaviti posebna
žalba u roku tri dana od dana uručenja, a izjavljena žalba ne odgađa izvršenje rješenja."
Conditions encoded: the conclusion allowing execution for security. -/
def securityExecutes : Norm Appeal Bool := exempt "čl. 155 st. 4" fun s => s.securityExecution = true

/-- An appeal against a decision seizing goods. -/
def witness : Appeal :=
  { onSpotBan := false, repeatedBan := false, seizure := true, securityExecution := false }

/-- An appeal against a decision ordering defects to be removed (čl. 117 tač. 1): none of the special
articles. -/
def ordinary : Appeal :=
  { onSpotBan := false, repeatedBan := false, seizure := false, securityExecution := false }

theorem collide : Collide seizureExecutes suspends witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    true, rfl, fun h => Bool.noConfusion h⟩

/-- Any provision of this act that allows execution pending appeal in some appeals but not in all is
settled over čl. 136 st. 2 by its express clause. -/
theorem settled_of_exempt (article : String) (p : Appeal → Prop) (hnot : ¬ p ordinary) :
    Settled (exempt article p) suspends := by
  refine ⟨⟨.express, rfl, .inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hnot (hp.2.2.1 ordinary trivial)
  | posterior => exact hp.2.2.1 rfl
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact (by decide : ¬ (1 : Nat) < 1) h
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- The rejection of BIH-0455, proved (čl. 127 st. 4). -/
theorem settled : Settled seizureExecutes suspends :=
  settled_of_exempt _ _ fun h => Bool.noConfusion h

theorem settled_121 : Settled banExecutes suspends :=
  settled_of_exempt _ _ fun h => Bool.noConfusion h

theorem settled_122 : Settled repeatedExecutes suspends :=
  settled_of_exempt _ _ fun h => Bool.noConfusion h

theorem settled_155 : Settled securityExecutes suspends :=
  settled_of_exempt _ _ fun h => Bool.noConfusion h

theorem not_genuine : ∀ s, ¬ GenuineConflictAt seizureExecutes suspends s :=
  fun _ => not_genuine_of_settled (.inl settled)

end BihLaw.Findings.Bih0455
