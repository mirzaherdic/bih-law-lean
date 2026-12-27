import BihLaw.Patterns.Numeric

/-!
# BIH-3351, blind cross-check (MH-2485)

Written from the claim, the corpus text and the method's rule on two fine ranges, before the first formalization was opened.

* Zakon o mirnom okupljanju (Kanton 10, 5/24) čl. 31: 'Novčanom kaznom od 100,00 KM do 300,00 KM kaznit će se za prekršaj fizička osoba sudionik mirnog
  okupljanja ako postupi suprotno članku 21. stavcima 2. i 3. i članku 25. ovog Zakona.' The list names separate breaches; each is enough.
* Čl. 25: 'Sudionicima mirnog okupljanja, promatračima, predstavnicima medija i osobama koje se kreću prema mjestu održavanja … zabranjeno je nošenje oružja,
  opasnih predmeta pogodnih za nanošenje ozljeda , nošenje i konzumacija alkoholnih pića.' Čl. 31 fines only the participants (čl. 2 f, čl. 21 st. 1: organiser, leader,
  stewards and those present); an observer is none (čl. 2 h).
* Čl. 2 a: a peaceful assembly is 'svako organizirano i spontano okupljanje osoba na javnom mjestu … radi javnog, nenasilnog izražavanja mišljenja'. It is therefore a public
  gathering; čl. 11 to 14 of the same law call it 'javno okupljanje' too.
* Zakon o oružju i streljivu (7/26) čl. 75 st. 1: 'Novčanom kaznom od 1000,00 KM do 1.500,00 KM kaznit će se fizička osoba za prekršaj, ako: … p) nosi oružje na javnim,
  vjerskim i športskim okupljanjima, te u odgojno - obrazovnim ustanovama, … (članak 34. stavak (6))'.
* Čl. 34 st. 6 has the exception 'osim u svrhu športskog streljačkog natjecanja'; čl. 5 takes out the armed forces, police and others who carry 'prema posebnim propisima';
  čl. 4 st. 2 applies the law to foreigners 'sa stalnim boravkom ili privremenim boravkom dužim od jedne godine', read here, against the finding, as leaving out the others.
* 'Oružje' is every weapon, 'svako vatreno oružje i oružje koje nije vatreno' (čl. 3 ff). The assembly law does not define the word; it is read alike.
* Čl. 3 z describes 'nošenje oružja' as carrying 'na temelju odgovarajuće isprave o oružju'. The act does not keep to it: čl. 34 st. 1 and čl. 75 st. 1 o speak of carrying
  without papers. The witness has the papers, so it is met on both readings; the priority is not the same (`settled_if_only_with_papers`).

One misdemeanour or two: FBiH Zakon o prekršajima čl. 24 st. 1 has a fine fixed for each of several misdemeanours. Both laws come from the same assembly, and both
forbid the same person the same carrying of the same thing at the same gathering, so this is one breach described twice, with one fine. An inference;
`no_collision_if_two` is the other reading. Čl. 19 lets a fine fall below the range in mitigating circumstances; the witness has none.

Priority: the assembly law is in force since 17. 7. 2024 (published 9. 7. 2024, čl. 34), the weapons law since 19. 5. 2026 (published 11. 5. 2026, čl. 93). Neither has a
clause on the other; čl. 92 of the weapons law ends only the weapons law before it. The earlier rule is strictly narrower, the later one general.
-/

namespace BihLaw.Findings.Bih3351CrossCheck

open BihLaw BihLaw.Patterns

/-- Where the thing is carried. -/
inductive Place where
  /-- 'mirno okupljanje' (assembly law čl. 2 a), a public gathering -/
  | peacefulAssembly
  /-- any other public, religious or sports gathering -/
  | otherGathering
  /-- an institution, enterprise, restaurant or marked place of čl. 34 st. 6 -/
  | listedPremises
  | elsewhere
  deriving DecidableEq, Repr

/-- The person's part in the gathering. -/
inductive Role where
  /-- organiser, leader, steward or person present (čl. 2 f, čl. 21 st. 1) -/
  | participant
  /-- observer, media, on the way there (čl. 25), or no part in it -/
  | other
  deriving DecidableEq, Repr

inductive Thing where
  | firearm
  /-- 'oružje koje nije vatreno' -/
  | otherWeapon
  /-- 'opasni predmeti pogodni za nanošenje ozljeda' that are not weapons -/
  | dangerousObject
  | alcohol
  deriving DecidableEq, Repr

def Thing.Weapon (t : Thing) : Prop := t = .firearm ∨ t = .otherWeapon

/-- A person carries a thing in Kanton 10, is guilty of it, and is fined for it. -/
structure Case where
  /-- 'fizička osoba' -/
  natural : Bool
  role : Role
  place : Place
  thing : Thing
  /-- has the papers for the weapon (čl. 3 z) -/
  papers : Bool
  /-- 'u svrhu športskog streljačkog natjecanja' -/
  shootingContest : Bool
  /-- soldier, police officer or other of čl. 5, carrying under special rules -/
  official : Bool
  /-- a foreigner without the residence of čl. 4 st. 2 -/
  shortStayForeigner : Bool
  /-- the circumstances of čl. 19 of the misdemeanour law -/
  mitigating : Bool
  deriving DecidableEq, Repr

def assemblyLaw : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o mirnom okupljanju"
    gazette := "Narodne novine Hercegbosanske županije 5/24", article := "čl. 31, čl. 25" }

def weaponsLaw (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o oružju i streljivu Hercegbosanske županije"
    gazette := "Narodne novine Hercegbosanske županije 7/26", article }

/-- The least fine: that of the range, or the 30 KM of čl. 22 st. 4 of the misdemeanour law when its čl. 19 lets the court go below the range. -/
def lowest (s : Case) (n : Nat) : Qty .fening := if s.mitigating then km 30 else km n

/-- Assembly law čl. 31 with čl. 25, for the weapon: a natural person who takes part in a peaceful assembly and carries a weapon is fined 100 to 300 KM. -/
def assemblyFine : Norm Case (Qty .fening) where
  source := assemblyLaw
  enacted := 20240717
  scope s := s.natural = true ∧ s.place = .peacefulAssembly ∧ s.role = .participant ∧ s.thing.Weapon
  deontic := within (fun s => lowest s 100) (fun _ => km 300)

/-- Čl. 34 st. 6: 'osim u svrhu športskog streljačkog natjecanja'. -/
def contest : Exception Case := { source := weaponsLaw "čl. 34 st. 6", holds := fun s => s.shootingContest = true }

/-- Čl. 5: 'Odredbe ovog zakona ne odnose se na pripadnike Oružanih snaga …, policijske službenike, … kada drže i nose oružje i streljivo prema posebnim propisima.' -/
def officials : Exception Case := { source := weaponsLaw "čl. 5", holds := fun s => s.official = true }

/-- Čl. 4 st. 2: 'Odredbe ovog zakona primjenjuju se i na strane državljane sa stalnim boravkom ili privremenim boravkom dužim od jedne godine.' -/
def foreigners : Exception Case := { source := weaponsLaw "čl. 4 st. 2", holds := fun s => s.shortStayForeigner = true }

/-- Weapons law čl. 75 st. 1 p with čl. 34 st. 6: a natural person who carries a weapon at a gathering or in a listed place is fined 1.000 to 1.500 KM. -/
def weaponsFine : Norm Case (Qty .fening) where
  source := weaponsLaw "čl. 75 st. 1 tač. p, čl. 34 st. 6"
  enacted := 20260519
  scope s := s.natural = true ∧ s.place ≠ .elsewhere ∧ s.thing.Weapon
  exceptions := [contest, officials, foreigners]
  deontic := within (fun s => lowest s 1000) (fun _ => km 1500)

/-- A spectator at a football match with a pistol: under the weapons law alone. -/
def atMatch : Case := ⟨true, .other, .otherGathering, .firearm, true, false, false, false, false⟩

theorem narrower : MoreSpecific assemblyFine weaponsFine := by
  refine ⟨fun s h => ⟨h.1, ?_, h.2.2.2⟩, atMatch, ⟨rfl, by decide, Or.inl rfl⟩, fun h => absurd h.2.1 (by decide)⟩
  intro hp
  rw [h.2.1] at hp
  cases hp

theorem special : PrevailsBy .specialis assemblyFine weaponsFine := ⟨rfl, rfl, narrower⟩

theorem later : PrevailsBy .posterior weaponsFine assemblyFine :=
  ⟨rfl, rfl, by simp [weaponsFine, assemblyFine, weaponsLaw, assemblyLaw], by decide, by decide⟩

/-- Every case under both rules without mitigating circumstances. -/
theorem conflict_each {s : Case} (ha : assemblyFine.applies s) (hb : weaponsFine.applies s) (hm : s.mitigating = false) :
    GenuineConflictAt assemblyFine weaponsFine s := by
  refine ⟨⟨ha, hb, ?_⟩, unsettled_specialis_posterior special later⟩
  intro c ⟨⟨_, h₁⟩, ⟨h₂, _⟩⟩
  have h₁' : c.val ≤ (km 300).val := h₁
  have h₂' : (lowest s 1000).val ≤ c.val := h₂
  simp [lowest, hm, km] at h₁' h₂'
  omega

/-- A citizen with a weapons card takes part in a peaceful protest with a pistol. -/
def witness : Case := ⟨true, .participant, .peacefulAssembly, .firearm, true, false, false, false, false⟩

theorem assembly_applies : assemblyFine.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inl rfl⟩

theorem weapons_applies : weaponsFine.applies witness := by
  refine ⟨⟨rfl, by decide, Or.inl rfl⟩, ?_⟩
  intro e he
  simp only [weaponsFine, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [contest, officials, foreigners, witness]

/-- The witness takes part in a peaceful assembly on a public square, which is a public gathering, and carries a pistol. He or she is no official, no short-stay foreigner
and not on the way to a contest, and nothing mitigates. Čl. 31 allows a fine of at most 300 KM, čl. 75 st. 1 p asks for at least 1.000 KM. The rule on assemblies is
the special and earlier one, the rule on weapons the general and later one. -/
theorem conflict : GenuineConflict assemblyFine weaponsFine :=
  ⟨witness, conflict_each assembly_applies weapons_applies rfl⟩

/-! ## Controls: the other readings -/

/-- Were the carrying two misdemeanours (misdemeanour law čl. 24), each would have its own fine, and both ranges could be kept: a pair of fines, one for each law. -/
theorem no_collision_if_two (s : Case) : ∃ f g : Qty .fening,
    (lowest s 100 ≤ f ∧ f ≤ km 300) ∧ (lowest s 1000 ≤ g ∧ g ≤ km 1500) := by
  refine ⟨km 300, km 1500, ⟨?_, Nat.le_refl _⟩, ⟨?_, Nat.le_refl _⟩⟩
  · show (lowest s 100).val ≤ (km 300).val
    simp only [lowest]; split <;> decide
  · show (lowest s 1000).val ≤ (km 1500).val
    simp only [lowest]; split <;> decide

/-- With mitigating circumstances a fine of 300 KM fits both. -/
theorem no_collision_if_mitigating {s : Case} (h : s.mitigating = true) : ¬ Collide assemblyFine weaponsFine s := by
  intro ⟨_, _, hc⟩
  refine hc (km 300) ⟨⟨?_, Nat.le_refl _⟩, ⟨?_, ?_⟩⟩
  · show (lowest s 100).val ≤ (km 300).val
    simp [lowest, h, km]
  · show (lowest s 1000).val ≤ (km 300).val
    simp [lowest, h, km]
  · show (km 300).val ≤ (km 1500).val
    decide

/-- What the later law gains where the conditions cross: it is settled over the earlier one. -/
theorem settled_of_crossing {a b : Norm Case (Qty .fening)} (hs : ¬ MoreSpecific b a) (hp : PrevailsBy .posterior a b)
    (hrank : a.source.rank = .law) (hrank' : b.source.rank = .law) (hj : b.source.jurisdiction = .canton "10")
    (hout : ¬ b.outranks a.source) (hy : ¬ a.yields b.source) (ho : ¬ b.overrides a.source) : Settled a b := by
  refine ⟨⟨.posterior, rfl, hp⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact hs h.2.2
  | posterior => exact Nat.lt_asymm h.2.2.2.2 hp.2.2.2.2
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · rw [hrank, hrank'] at h; exact absurd h (by decide)
    · rw [hj] at h; cases h
    · exact hout h
  | express =>
    rcases h with h | ⟨h, _⟩
    · exact hy h
    · exact ho h

/-- Čl. 3 z taken literally: only carrying with the papers is 'nošenje' in čl. 75 st. 1 p. -/
def weaponsFineWithPapers : Norm Case (Qty .fening) :=
  { weaponsFine with scope := fun s => weaponsFine.scope s ∧ s.papers = true }

/-- Then a participant with an unregistered weapon falls under the assembly law alone, the conditions cross, and the later weapons law prevails. This reading would leave
čl. 34 st. 1 and čl. 75 st. 1 o, on carrying without papers, nothing to forbid, so it is not taken. -/
theorem settled_if_only_with_papers : Settled weaponsFineWithPapers assemblyFine := by
  refine settled_of_crossing ?_ later rfl rfl rfl id id id
  intro h
  have := (h.1 { witness with papers := false } ⟨rfl, rfl, rfl, Or.inl rfl⟩).2
  exact absurd this (by decide)

/-- Čl. 25 compared whole, with dangerous objects and drink. -/
def assemblyFineWhole : Norm Case (Qty .fening) :=
  { assemblyFine with scope := fun s => s.natural = true ∧ s.place = .peacefulAssembly ∧ s.role = .participant }

/-- Then the conditions cross and the later weapons law prevails. A weapon, another dangerous object and drink are different facts, so they are compared one by one. -/
theorem settled_if_whole : Settled weaponsFine assemblyFineWhole := by
  refine settled_of_crossing ?_ later rfl rfl rfl id id id
  intro h
  have := (h.1 { witness with thing := .alcohol } ⟨rfl, rfl, rfl⟩).2.2
  rcases this with h | h <;> cases h

/-- The residence of čl. 4 st. 2 written as a condition of the weapons law's rule instead of an exception. -/
def weaponsFineResidents : Norm Case (Qty .fening) :=
  { weaponsFine with scope := fun s => weaponsFine.scope s ∧ s.shortStayForeigner = false }

/-- Then a visiting foreigner falls under the assembly law alone and the weapons law prevails. The result rests on reading čl. 4 st. 2 as an exception or as no limit at
all: čl. 75 fines 'fizička osoba', and čl. 41 has duties for foreigners who only visit. -/
theorem settled_if_residence_is_condition : Settled weaponsFineResidents assemblyFine := by
  refine settled_of_crossing ?_ later rfl rfl rfl id id id
  intro h
  have := (h.1 { witness with shortStayForeigner := true } ⟨rfl, rfl, rfl, Or.inl rfl⟩).2
  exact absurd this (by decide)

/-- Without any limit in čl. 4 st. 2 the conflict stands as it is. -/
def weaponsFineEveryone : Norm Case (Qty .fening) := { weaponsFine with exceptions := [contest, officials] }

theorem conflict_if_everyone : GenuineConflict assemblyFine weaponsFineEveryone := by
  refine ⟨witness, ⟨assembly_applies, ⟨weapons_applies.1, fun e he => weapons_applies.2 e ?_⟩, ?_⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, narrower⟩ later⟩
  · simp only [weaponsFineEveryone, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [weaponsFine]
  · exact (conflict_each assembly_applies weapons_applies rfl).1.2.2

/-- Čl. 4 st. 1 lets persons carry weapons 'samo po odredbama ovog zakona'. It says who may carry, not which law prevails; even as a clause of priority it would leave the
special rule pointing the other way. -/
theorem conflict_if_only_this_law :
    GenuineConflict assemblyFine { weaponsFine with overrides := fun _ => True } :=
  ⟨witness, ⟨assembly_applies, weapons_applies, (conflict_each assembly_applies weapons_applies rfl).1.2.2⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, narrower⟩ later⟩

end BihLaw.Findings.Bih3351CrossCheck
