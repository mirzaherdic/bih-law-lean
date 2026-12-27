import BihLaw.Defeasible

/-!
# BIH-3745 (rejected): naturalisation without giving up the earlier citizenship (Zakon o državljanstvu BiH čl. 9 st. 1 tač. f, čl. 10 st. 1 tač. b) and the treaty of Ustav BiH čl. I st. 7 tač. d

Formalized in MH-2475.

* Law čl. 9 st. 1 tač. f: 'Odricanje ili gubitak ranijeg državljanstva se neće zahtijevati ako ovo nije dozvoljeno ili se ne može razumno zahtijevati'. Čl. 10 st. 1 tač. b says the same for a spouse.
* Constitution čl. I st. 7 tač. d: 'Državljani Bosne i Hercegovine mogu imati državljanstvo druge države, pod uslovom da postoji bilateralni ugovor između Bosne i Hercegovine i te države kojim
  se to pitanje uređuje'.

**What tač. d says where there is no treaty.** The Constitutional Court of BiH read it in U 9/11 of 23 September 2011 (ustavnisud.ba, U-9-11-457661.pdf; read for this issue, not in `corpus/`), on the
articles of this law that took the citizenship of BiH from those who had another one without a treaty:

* § 35: 'član I/7.d), nigdje ne propisuje da će se državljani Bosne i Hercegovine koji imaju državljanstvo druge države morati odreći državljanstva druge države ukoliko nije zaključen bilateralni
  ugovor između te države i Bosne i Hercegovine ako žele da zadrže i državljanstvo Bosne i Hercegovine';
* § 37: such conditions 'ne izražavaju volju ustavotvorca, niti ih propisuju relevantne odredbe Ustava';
* § 43: the Court's decisions are final and binding (Constitution čl. VI).

So tač. d allows a second citizenship under a treaty and orders nobody to give one up where there is none. The law says that in two cases giving it up is not required. Two permissions do not clash.

**This is an inference.** The Court spoke of keeping the citizenship of BiH, above all by people who had it from birth, and not of čl. 9 and 10. But whoever is naturalised is from then on one of the
'državljani … koji imaju državljanstvo druge države', and tač. d makes no difference between them. The literal reading, a ban without a treaty, is the control `conflict_if_ban`.
-/

namespace BihLaw.Findings.Bih3745

open BihLaw

/-- A foreigner who asks for the citizenship of BiH. -/
structure Applicant where
  /-- the other conditions of čl. 9 st. 1, or for a spouse of čl. 10 st. 1, are met, and čl. 9 st. 2 does not stand in the way -/
  otherConditions : Bool
  /-- the earlier state allows its citizenship to be given up -/
  renunciationAllowed : Bool
  /-- a treaty with that state, approved by the Parliamentary Assembly, regulates dual citizenship -/
  treaty : Bool
  deriving Repr

/-- The citizenships the person has afterwards. -/
structure Citizenships where
  bih : Bool
  earlier : Bool
  deriving Repr

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

def constitution : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine",
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09", article := "čl. I st. 7 tač. d" }

/-- Law čl. 9 st. 1 tač. f and čl. 10 st. 1 tač. b, second sentences. `unreasonable` is the authority's answer to 'ne može se razumno zahtijevati'; every theorem holds whatever it is. -/
def keepEarlier (unreasonable : Applicant → Prop) : Norm Applicant Citizenships :=
  { source := law "čl. 9 st. 1 tač. f, čl. 10 st. 1 tač. b"
    scope := fun s => s.otherConditions = true ∧ (s.renunciationAllowed = false ∨ unreasonable s)
    deontic := .permission fun _ c => c.bih = true }

/-- Constitution čl. I st. 7 tač. d as the Constitutional Court reads it: under a treaty both citizenships are allowed; nothing is ordered where there is none. -/
def dualWithTreaty : Norm Applicant Citizenships :=
  { source := constitution
    scope := fun s => s.treaty = true
    deontic := .permission fun _ c => c.bih = true ∧ c.earlier = true }

/-- The rejection. -/
theorem not_genuine (u : Applicant → Prop) : ¬ GenuineConflict (keepEarlier u) dualWithTreaty :=
  fun ⟨_, h, _⟩ => h.2.2

/-! ## The reading not taken -/

/-- Tač. d as a ban: whoever is a citizen of BiH has no other citizenship without a treaty. -/
def banWithoutTreaty : Norm Applicant Citizenships :=
  { source := constitution
    scope := fun _ => True
    deontic := .duty fun s c => c.bih = true → c.earlier = true → s.treaty = true }

/-- A foreigner whose state does not let its citizens give up its citizenship and has no treaty with BiH. -/
def witness : Applicant := { otherConditions := true, renunciationAllowed := false, treaty := false }

/-- On that reading the law allows what the Constitution forbids, and the ranks do not settle it. -/
theorem conflict_if_ban (u : Applicant → Prop) : GenuineConflict (keepEarlier u) banWithoutTreaty :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, .inl rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
      ⟨true, true⟩, rfl, fun h => Bool.false_ne_true (h rfl rfl)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩

/-- With a treaty nothing collides on that reading either. -/
theorem no_collision_with_treaty (u : Applicant → Prop) (s : Applicant) (h : s.treaty = true) :
    ¬ Collide (keepEarlier u) banWithoutTreaty s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ _ => h

end BihLaw.Findings.Bih3745
