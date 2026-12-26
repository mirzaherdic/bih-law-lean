import BihLaw.Defeasible

/-!
# BIH-2034, cross-check (MH-1806)

Second formalization, written without reading `BihLaw.Findings.Bih2034` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1806 and the text in `corpus/`.

**The law** (Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta BiH). Čl. 61: "Strani državljanin i lice
bez državljanstva plaćaju troškove obrazovanja, ukoliko međunarodnim ugovorima, sporazumima ili drugim aktima nije
drugačije utvrđeno." It stands in DIO ČETVRTI, GLAVA II "UPIS UČENIKA U SREDNJU ŠKOLU" (čl. 56 to 64), and čl. 8 st. 3 of
the same law makes primary education free for all children. So the duty is read here for **secondary** education only;
nothing below rests on primary education. Čl. 10 st. 2: "Srednje obrazovanje u školama čiji je osnivač Distrikt je
besplatno u smislu plaćanja bilo kakvih naknada ili taksi za pohađanje škole." Čl. 61 is the special rule against it.
Čl. 16 gives foreign and stateless persons the right to primary and secondary education under the law and the treaties.

**The Statute** (Statut Brčko distrikta BiH). Čl. 15 st. 1: "Svako lice u Distriktu ima jednako pravo na obrazovanje bez
diskriminacije. Osnovno obrazovanje je obavezno i besplatno. Srednjoškolsko obrazovanje je besplatno, i može biti obavezno
ukoliko je to predviđeno zakonima Distrikta." 'Svako lice u Distriktu' is wider than the 'stanovnik' of čl. 11 and the
'državljani' of čl. 13 st. 2; no clause lets a law provide otherwise on the cost. St. 2 leaves private schools to the law,
so the rule is taken here for the District's public schools only.

**'Ili drugim aktima'.** Whether these words reach the Statute decides the pair. They are read here as acts of the kind
listed before them, which settle the costs of certain foreign pupils (an exchange programme, a decision of the District):
the Statute frees everyone, so if it were such an act čl. 61 would never oblige anyone to pay in a public secondary school,
and the rule would be empty. The other reading is proved too (`settled_if_statute_is_other_act`): there čl. 61 gives way.

**Other acts looked at.** Okvirni zakon o osnovnom i srednjem obrazovanju u BiH čl. 17 st. 2: secondary education in public
institutions is free 'u skladu sa zakonom', which refers back to the competent law and so settles nothing here. Revised
European Social Charter čl. 17 st. 2 a aims at free secondary education for children and young persons. Zakon o strancima
čl. 58 st. 5 gives some foreigners access to education as BiH nationals, and the Zakon o azilu gives those under protection
a right to education. Whoever such an act frees is outside the duty (`exempt`); the witness is none of them.
-/

namespace BihLaw.Findings.Bih2034CrossCheck

open BihLaw

inductive Citizenship where
  | bih
  | foreign
  | stateless
  deriving DecidableEq, Repr

inductive Level where
  | primary
  | secondary
  deriving DecidableEq, Repr

/-- A person being educated in a school. -/
structure Situation where
  /-- the school works in the District under its law -/
  inDistrict : Bool
  /-- the District founded the school (čl. 10 st. 2, čl. 22) -/
  publicSchool : Bool
  level : Level
  citizenship : Citizenship
  /-- an international treaty, an agreement or another act on such pupils provides otherwise on the costs (čl. 61) -/
  exempt : Bool
  deriving DecidableEq, Repr

/-- Whether the pupil pays the costs of the education. -/
inductive Conduct where
  | pupilPays
  | pupilDoesNotPay
  deriving DecidableEq, Repr

def lawSource : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)"
    article := "čl. 61" }

def statuteSource : Source :=
  { jurisdiction := .brcko, rank := .constitution
    act := "Statut Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, 14. 1. 2010.), 40/26 (Amandman I)"
    article := "čl. 15 st. 1" }

/-- Čl. 61: 'strani državljanin i lice bez državljanstva', secondary education (by its place in the law), 'ukoliko
međunarodnim ugovorima, sporazumima ili drugim aktima nije drugačije utvrđeno'. They pay the costs. -/
def foreignPupilsPay : Norm Situation Conduct where
  source := lawSource
  enacted := 20080424
  scope s := s.inDistrict = true ∧ s.level = .secondary ∧ (s.citizenship = .foreign ∨ s.citizenship = .stateless) ∧
    s.exempt = false
  deontic := .duty fun _ c => c = .pupilPays

/-- Čl. 15 st. 1: 'svako lice u Distriktu', primary and secondary education, in a public school (st. 2). The education is
free: the pupil does not pay for it. The day the Statute entered into force is not known from the corpus; it is not needed,
since the ranks differ. -/
def freeEducation : Norm Situation Conduct where
  source := statuteSource
  scope s := s.inDistrict = true ∧ s.publicSchool = true
  deontic := .duty fun _ c => c = .pupilDoesNotPay

/-- A foreign national enrolled in a public secondary school in Brčko; no treaty, agreement or other act on such pupils
settles the costs otherwise. -/
def witness : Situation := ⟨true, true, .secondary, .foreign, false⟩

theorem law_applies : foreignPupilsPay.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl, rfl⟩

theorem statute_applies : freeEducation.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

/-- The pupil of `witness` is a foreigner in secondary education, so čl. 61 makes the pupil pay its costs; the pupil is also
a person in the District, whose secondary education the Statute makes free. No conduct meets both. The law is below the
Statute, and neither text gives way to the other. -/
theorem conflict : GenuineConflict foreignPupilsPay freeEducation :=
  ⟨witness, ⟨law_applies, statute_applies, fun _ ⟨h, h'⟩ => by rw [h] at h'; cases h'⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Statute, the higher act, is the one to apply. -/
theorem statute_prevails : Prevails freeEducation foreignPupilsPay witness :=
  (superior_beats_posterior (a := freeEducation) (b := foreignPupilsPay) rfl (by decide) (fun h => h) (fun h => h) statute_applies law_applies).2

/-- The reading not taken: 'drugim aktima' includes the Statute, so čl. 61 gives way to it. -/
def foreignPupilsPayUnlessAnyAct : Norm Situation Conduct :=
  { foreignPupilsPay with yields := fun src => src.act = statuteSource.act }

/-- On that reading the Statute displaces čl. 61 by the article's own words, and the pair is no defect. -/
theorem settled_if_statute_is_other_act : Settled freeEducation foreignPupilsPayUnlessAnyAct := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => cases (show Rank.law = Rank.constitution from hp.2.1)
  | posterior => cases (show Rank.law = Rank.constitution from hp.2.1)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior => exact hp.2 rfl

/-- Why it is not taken: every case of čl. 61 in a public school would be a case of the Statute, so the duty to pay would
never govern there. -/
theorem empty_if_statute_is_other_act {s : Situation} (h : foreignPupilsPay.applies s) (hp : s.publicSchool = true) :
    freeEducation.applies s :=
  Norm.applies_of_no_exceptions rfl ⟨h.1.1, hp⟩

/-- A pupil whom a treaty, an agreement or another act on such pupils frees is outside čl. 61: no collision. -/
theorem no_collision_if_exempt {s : Situation} (h : s.exempt = true) : ¬ Collide foreignPupilsPay freeEducation s :=
  fun hc => by have := hc.1.1.2.2.2; rw [h] at this; cases this

end BihLaw.Findings.Bih2034CrossCheck
