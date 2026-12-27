import BihLaw.Defeasible

/-!
# BIH-3479, blind cross-check (MH-2553)

Independent second formalization, from the claim and the corpus text only. Čl. 244 st. 2 punishes whoever destroys or damages, among
other things, a 'drugi predmet koji je od posebnog kulturnog ili istorijskog značaja', with the range of st. 1 (six months to five
years). St. 4 gives one to eight years when the acts of st. 1, 2 and 3 are committed 'prema predmetu ili spomeniku posebnog istorijskog
ili kulturnog značaja'. For that object the ground of the graver paragraph is already a condition of the basic one.
Čl. 52 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'. One act, so no continued offence (čl. 57
st. 5). The witness sentence lies above a ceiling, so mitigation (čl. 53, 54) does not matter.
-/

namespace BihLaw.Findings.Bih3479CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- What the person does (čl. 244 st. 1 to 3). -/
inductive Act where
  /-- 'prisvoji' in research, excavation or in another way (st. 1) -/
  | appropriates
  /-- 'uništi' (st. 2) -/
  | destroys
  /-- 'ošteti' (st. 2) -/
  | damages
  /-- unauthorised works or excavation by which a monument is seriously damaged or destroyed (st. 3) -/
  | unauthorisedWorks
  deriving DecidableEq

/-- What the act is directed at. -/
inductive Thing where
  /-- 'spomenik kulture' -/
  | monument
  /-- 'zaštićeni objekat prirode' -/
  | natureObject
  /-- 'stvar koja predstavlja javno dobro' -/
  | publicGood
  /-- any other object: under st. 2 only if it is 'od posebnog kulturnog ili istorijskog značaja' -/
  | otherObject
  deriving DecidableEq

/-- One person's intentional act on one thing. -/
structure Situation where
  act : Act
  thing : Thing
  /-- 'protivpravno' (st. 2) -/
  unlawful : Bool
  /-- the thing is one st. 1 names: excavated material or a find of cultural or historical significance, archive material, a natural rarity -/
  findOrArchive : Bool
  /-- 'velika šteta' (st. 4), the other ground of the graver paragraph; the witness does not use it -/
  greatDamage : Bool

/-- The special significance, in both paragraphs. The words are the same but for their order, and are read as one term. -/
def special : OpenTerm Situation where
  term := "posebnog istorijskog ili kulturnog značaja"
  source := kz "čl. 244 st. 4, čl. 244 st. 2"
  decidedBy := "sud u krivičnom postupku"
  why := "The code gives no measure of when an object's cultural or historical significance is special."

/-- An act of st. 1: appropriating a find, archive material or a natural rarity. -/
def BasicAppropriation (s : Situation) : Prop := s.act = .appropriates ∧ s.findOrArchive = true

/-- An act of st. 2: 'Ko protivpravno uništi ili ošteti spomenik kulture, zaštićeni objekat prirode ili drugi predmet koji je od
posebnog kulturnog ili istorijskog značaja, ili stvar koja predstavlja javno dobro'. The relative clause is read with 'drugi predmet'
(singular). -/
def BasicDestruction (s : Situation) : Prop :=
  (s.act = .destroys ∨ s.act = .damages) ∧ s.unlawful = true ∧
    (s.thing = .monument ∨ s.thing = .natureObject ∨ s.thing = .publicGood ∨ special.Holds s)

/-- Čl. 244 st. 2 with st. 1: 'kaznom zatvora od šest mjeseci do pet godina', in months. -/
def BasicBand (m : Nat) : Prop := 6 ≤ m ∧ m ≤ 60

/-- Čl. 244 st. 4: 'kaznom zatvora od jedne do osam godina', in months. -/
def GraverBand (m : Nat) : Prop := 12 ≤ m ∧ m ≤ 96

/-- Čl. 244 st. 2, as a limit on the sentence (čl. 52 st. 1). -/
def basic : Norm Situation Nat where
  source := kz "čl. 244 st. 2, čl. 244 st. 1, čl. 52 st. 1"
  scope := BasicDestruction
  deontic := .duty fun _ m => BasicBand m

/-- Čl. 244 st. 4: 'Ako su djela iz st. 1, 2. i 3. ovog člana izvršena prema predmetu ili spomeniku posebnog istorijskog ili
kulturnog značaja, ili je tim djelima prouzrokovana velika šteta'. It grades the acts of all three paragraphs. -/
def graver : Norm Situation Nat where
  source := kz "čl. 244 st. 4, čl. 52 st. 1"
  scope s := (BasicAppropriation s ∨ BasicDestruction s ∨ s.act = .unauthorisedWorks) ∧
    (special.Holds s ∨ s.greatDamage = true)
  deontic := .permission fun _ m => GraverBand m

/-- A person unlawfully burns a medieval charter that is no declared monument. -/
def witness : Situation :=
  { act := .destroys, thing := .otherObject, unlawful := true, findOrArchive := false, greatDamage := false }

/-- Only st. 4: a find is appropriated, with great damage. -/
def appropriatedFind : Situation :=
  { act := .appropriates, thing := .otherObject, unlawful := true, findOrArchive := true, greatDamage := true }

/-- Only st. 2, where the court finds no special significance: a bench in a public park is broken. -/
def publicBench : Situation := { witness with thing := .publicGood }

/-- A person unlawfully burns a medieval charter that is no declared monument, and the court finds it of special historical
significance (`hs`). That finding brings the act under st. 2 ('drugi predmet koji je od posebnog … značaja') and under st. 4 at once.
Seven years lie in the range of st. 4 and above the ceiling of st. 2. The paragraphs as written cross: st. 4 also grades appropriation
(st. 1), and st. 2 also covers things without special significance (`hb`), so *specialis* does not order them. -/
theorem conflict (hs : Determined [special] witness) (hb : ¬ special.Holds publicBench) : GenuineConflict graver basic := by
  have h : special.Holds witness := hs _ (by simp)
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 84, ?_, ?_⟩, ?_⟩
  · exact ⟨Or.inr (Or.inl ⟨Or.inl rfl, rfl, Or.inr (Or.inr (Or.inr h))⟩), Or.inl h⟩
  · simp [graver]
  · exact ⟨Or.inl rfl, rfl, Or.inr (Or.inr (Or.inr h))⟩
  · simp [basic]
  · simp [GraverBand]
  · simp [BasicBand]
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := appropriatedFind)
        (by simp [graver, BasicAppropriation, appropriatedFind])
        (by simp [basic, BasicDestruction, appropriatedFind]))
      (not_moreSpecific_of (t := publicBench)
        (by simp [basic, BasicDestruction, publicBench, witness])
        (by simp [graver, hb]; simp [publicBench, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## The alternatives compared one by one -/

/-- St. 2 for its third alternative alone: destroying or damaging an object because it is of special significance. -/
def basicSpecialObject : Norm Situation Nat :=
  { basic with scope := fun s => BasicDestruction s ∧ special.Holds s }

/-- St. 4 for the acts of st. 2 on its first ground alone. -/
def graverSpecialObject : Norm Situation Nat :=
  { graver with scope := fun s => BasicDestruction s ∧ special.Holds s }

/-- The same conflict when st. 2 and st. 4 are compared alternative by alternative: for the object of special significance the
conditions are the same, so st. 2 would never apply to it if st. 4 took the case. This needs only the finding on the witness. -/
theorem conflict_same_alternative (hs : Determined [special] witness) :
    GenuineConflict graverSpecialObject basicSpecialObject := by
  have h : special.Holds witness := hs _ (by simp)
  have hd : BasicDestruction witness := ⟨Or.inl rfl, rfl, Or.inr (Or.inr (Or.inr h))⟩
  exact ⟨witness, ⟨⟨⟨hd, h⟩, by simp [graverSpecialObject, graver]⟩, ⟨⟨hd, h⟩, by simp [basicSpecialObject, basic]⟩,
    84, by simp [GraverBand], by simp [BasicBand]⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- St. 4 for the acts of st. 2 only, on both grounds. -/
def graverDestruction : Norm Situation Nat :=
  { graver with scope := fun s => BasicDestruction s ∧ (special.Holds s ∨ s.greatDamage = true) }

/-- Control: if st. 4 is compared with the whole of st. 2 for destruction only, it is the narrower rule and prevails. That is the usual
relation of a graver paragraph to the basic one. The words 'drugi predmet koji je od posebnog … značaja' in st. 2 would then have no case. -/
theorem settled_if_whole_destruction_compared (hb : ¬ special.Holds publicBench) : Settled graverDestruction basic :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, publicBench, by simp [basic, BasicDestruction, publicBench, witness],
      by simp [graverDestruction, hb]; simp [publicBench, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3479CrossCheck
