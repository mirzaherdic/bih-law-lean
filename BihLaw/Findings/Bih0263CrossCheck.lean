import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0263, cross-check (MH-640)

Second formalization, written without reading `BihLaw.Findings.Bih0263` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-640 and the texts in
`corpus/canton-unsko-sanski/zakon-o-predskolskom-odgoju-i-obrazovanju/` (Službeni glasnik USK 5/26, no amending
law; in force on the eighth day after publication on 10 March 2026, čl. 98),
`corpus/canton-unsko-sanski/pedagoski-standardi-i-normativi-za-predskolski-odgoj-i-obrazovanje/` (27/18 with
31/21, 26/22 and 25/25 applied by the project, not an official consolidation; chapter X st. 4 is unchanged by them)
and `corpus/state/okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH
88/07, no amending law; in force the day after publication on 20 November 2007, čl. 55).

**The cantonal law.** Zakon o predškolskom odgoju i obrazovanju (USK 5/26):

* čl. 41 st. 2: "Radno mjesto odgajatelja u predškolskoj ustanovi može imati osoba koja, uz opće uvjete propisane
  ovim Zakonom, ima višu (VI) ili visoku školsku spremu (VII) nastavničkog smjera, odnosno osoba sa završenim I, II
  i III ciklusom bolonjskog visokoobrazovnog procesa ili ekvivalent na nastavničkom fakultetu - smjer odgajatelj."
* čl. 48 st. 4: "Poslove odgajatelja u predškolskoj ustanovi mogu obavljati lica koja, pored općih uvjeta u
  pogledu stručne spreme, imaju završen VI ili VII stepen stručne spreme, odnosno I, II ili III ciklus bolonjskog
  sistema obrazovanja ili ekvivalent."
* čl. 41 st. 1: educators carry out the educational activities; čl. 42 st. 1: the general conditions
  (citizenship, age over 18, the diploma "utvrđen ovim Zakonom ili Pedagoškim standardima i normativima", health,
  no conviction or criminal proceedings, čl. IX.1 of the Constitution).
* čl. 93 st. 1: educators with viša qualification who met the conditions under the regulations in force before the
  law "mogu i dalje obavljati rad" — incumbents; the witness is hired under 5/26 and is not one.
* čl. 96 st. 2: until new standards are adopted, the existing Pedagoški standardi (27/18, 31/21, 26/22 i 25/25)
  apply. čl. 6 and čl. 48 st. 1 refer to the framework law, but neither is a clause by which čl. 41 or čl. 48
  yields to it ("ako … nije drugačije određeno").

**The standards.** Pedagoški standardi i normativi (USK 27/18, …, 25/25), chapter X st. 4: "Stručna sprema
odgajatelja: a) Završen prvi ciklus visokog obrazovanja ili ekvivalent, usmjerenje predškolski odgoj i
obrazovanje; b) Završeno više obrazovanje, usmjerenje predškolski odgoj i obrazovanje." A Government bylaw; a
second norm (`uskStandards`).

**The state law.** Okvirni zakon o predškolskom odgoju i obrazovanju u BiH (88/07):

* čl. 54 st. 1: "Stupanjem na snagu ovog zakona, odgajatelji koji rade s djecom u odgojno-obrazovnom procesu
  moraju imati visoku stručnu spremu u oblasti predškolskog odgoja."
* čl. 54 st. 2: "Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom školskom spremom mogu ostati u
  odgojno-obrazovnom procesu do odlaska u penziju." (`Exception`)
* čl. 54 st. 3: "Prijelazni period za zaposlene s neodgovarajućom stručnom spremom regulira se zakonom koji utvrde
  nadležne obrazovne vlasti." Read as covering those employed when the framework law entered into force (a
  transitional period is for incumbents); kept as an `Exception` for them, which favours the canton.
* čl. 3: the competent authorities of the cantons and the registered institutions must apply the law's norms;
  čl. 51: cantons had to harmonise their laws within six months. So the state norm binds the canton.
* čl. 29 st. 2 and čl. 30 distinguish "visoka", "viša" and "srednja" stručna sprema: viša (VI) is not visoka.

**Readings.**

* "visoka stručna sprema" is read as broadly as the text allows: the old VII level or any completed Bologna cycle.
  The conflict does not rest on the disputed equivalence of a first cycle; the witness has viša (VI).
* A viša qualification in preschool education (e.g. a pedagoška akademija, branch for educators) is "nastavničkog
  smjera" in the sense of čl. 41 st. 2, whose second limb names the "nastavnički fakultet - smjer odgajatelj".
* čl. 54 st. 1, though placed among the transitional provisions, states the qualification all educators working
  with children must have from 2007 on; st. 2 and st. 3 carve out incumbents only.

**The collision.** A person who first takes up the post of educator in a preschool institution in the canton
after 5/26 entered into force, meets the general conditions, holds a viša (VI) qualification in preschool
education and works with children in the educational process; three years of service, not employed when the
framework law entered into force. Cantonal čl. 41 st. 2 with čl. 48 st. 4 allows the person to hold the post, and so does
chapter X st. 4 tač. b of the standards; state čl. 54 st. 1 forbids it (`conflict`, `conflict_standards`).

**Priority.** Cantonal law (and a cantonal bylaw) against state law; neither yields: genuine
(`unsettled_of_order_ne`).

**Controls.** With visoka qualification in preschool education the state norm is met
(`no_collision_visoka`); an educator with viša qualification and more than 20 years of service is excepted by
st. 2 (`no_collision_long_service`); one employed in 2007 with an inappropriate qualification by st. 3
(`no_collision_incumbent_2007`).
-/

namespace BihLaw.Findings.Bih0263CrossCheck

open BihLaw

/-- Levels of qualification as the acts name them. -/
inductive Level where
  /-- srednja (IV) -/
  | srednja
  /-- viša (VI) -/
  | visa
  /-- visoka (VII) -/
  | visoka
  /-- a completed first, second or third Bologna cycle -/
  | bologna (cycle : Nat)
  deriving Repr, DecidableEq

/-- A person in the post of educator in a preschool institution in the canton. -/
structure Situation where
  /-- the post is that of educator ("odgajatelj") in a preschool institution in the canton -/
  educatorPost : Bool
  /-- works with children in the educational process (state čl. 54 st. 1) -/
  worksWithChildren : Bool
  /-- meets the general conditions of USK čl. 42 st. 1 -/
  generalConditions : Bool
  level : Level
  /-- the qualification is of a teaching branch ("nastavničkog smjera") -/
  teachingBranch : Bool
  /-- the qualification is in preschool education ("usmjerenje predškolski odgoj i obrazovanje") -/
  preschoolField : Bool
  /-- years of service ("staž") -/
  yearsOfService : Nat
  /-- employed as educator when the framework law entered into force (21 November 2007) -/
  employedAtFrameworkEntry : Bool
  deriving Repr, DecidableEq

/-- Whether the person holds the post (works as educator). -/
structure Conduct where
  holdsPost : Bool
  deriving Repr, DecidableEq

def uskLawSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article }

def uskStdSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pedagoški standardi i normativi za predškolski odgoj i obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/18, 31/21, 26/22, 25/25", article }

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

def Level.isBologna : Level → Bool
  | .bologna c => 1 ≤ c && c ≤ 3
  | _ => false

/-- USK čl. 41 st. 2: VI or VII of a teaching branch, or a Bologna cycle at a teaching faculty, branch educator. -/
def art41Qualified (s : Situation) : Prop :=
  ((s.level = .visa ∨ s.level = .visoka) ∧ s.teachingBranch = true) ∨
    (s.level.isBologna = true ∧ s.teachingBranch = true ∧ s.preschoolField = true)

/-- USK čl. 48 st. 4: VI or VII, or a Bologna cycle. -/
def art48Qualified (s : Situation) : Prop :=
  s.level = .visa ∨ s.level = .visoka ∨ s.level.isBologna = true

/-- USK čl. 41 st. 2 with čl. 48 st. 4. Conditions: the educator's post in a preschool institution; the general
conditions; the qualification both articles name. Allows holding the post. -/
def uskLaw : Norm Situation Conduct :=
  { source := uskLawSrc "čl. 41 st. 2, čl. 48 st. 4",
    scope := fun s => s.educatorPost = true ∧ s.generalConditions = true ∧ art41Qualified s ∧ art48Qualified s,
    deontic := .permission fun _ c => c.holdsPost = true }

/-- Standards chapter X st. 4: a) a first cycle or equivalent, b) viša education, each in preschool education.
Conditions: the educator's post; that qualification. Allows holding the post. -/
def uskStandards : Norm Situation Conduct :=
  { source := uskStdSrc "čl. X st. 4",
    scope := fun s => s.educatorPost = true ∧ s.preschoolField = true ∧
      (s.level.isBologna = true ∨ s.level = .visoka ∨ s.level = .visa),
    deontic := .permission fun _ c => c.holdsPost = true }

/-- "visoka stručna sprema", read broadly: VII or any Bologna cycle. -/
def visokaLevel (s : Situation) : Prop := s.level = .visoka ∨ s.level.isBologna = true

/-- State čl. 54 st. 1. Conditions: an educator working with children in the educational process. Duty: hold the
post only with visoka qualification in preschool education. Exceptions: st. 2 (more than 20 years of service with
viša or srednja), st. 3 (employed in 2007 with an inappropriate qualification: transitional period by cantonal
law). -/
def stateDuty : Norm Situation Conduct :=
  { source := stateSrc "čl. 54 st. 1",
    scope := fun s => s.educatorPost = true ∧ s.worksWithChildren = true,
    exceptions :=
      [{ source := stateSrc "čl. 54 st. 2",
         holds := fun s => 20 < s.yearsOfService ∧ (s.level = .visa ∨ s.level = .srednja) },
       { source := stateSrc "čl. 54 st. 3",
         holds := fun s => s.employedAtFrameworkEntry = true ∧ ¬ (visokaLevel s ∧ s.preschoolField = true) }],
    deontic := .duty fun s c => c.holdsPost = true → visokaLevel s ∧ s.preschoolField = true }

/-- The witness: a new educator in 2026, general conditions met, viša (VI) in preschool education (a teaching
branch), working with children, three years of service, not employed in 2007. -/
def witness : Situation :=
  { educatorPost := true, worksWithChildren := true, generalConditions := true, level := .visa,
    teachingBranch := true, preschoolField := true, yearsOfService := 3, employedAtFrameworkEntry := false }

theorem state_applies : stateDuty.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp [stateDuty] at he
  rcases he with rfl | rfl
  · intro ⟨h, _⟩; exact absurd h (by decide)
  · intro ⟨h, _⟩; cases h

theorem not_compliant : ¬ (true = true → visokaLevel witness ∧ witness.preschoolField = true) := by
  intro h
  rcases (h rfl).1 with h | h <;> cases h

theorem collide : Collide uskLaw stateDuty witness :=
  ⟨⟨⟨rfl, rfl, Or.inl ⟨Or.inl rfl, rfl⟩, Or.inl rfl⟩, fun e he => by cases he⟩, state_applies,
    ⟨true⟩, rfl, not_compliant⟩

theorem collide_standards : Collide uskStandards stateDuty witness :=
  ⟨⟨⟨rfl, rfl, Or.inr (Or.inr rfl)⟩, fun e he => by cases he⟩, state_applies, ⟨true⟩, rfl, not_compliant⟩

theorem unsettled : ¬ Settled uskLaw stateDuty ∧ ¬ Settled stateDuty uskLaw :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

theorem unsettled_standards : ¬ Settled uskStandards stateDuty ∧ ¬ Settled stateDuty uskStandards :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- A person newly in the post of educator in a preschool institution in the canton (2026), meeting the general
conditions, with a viša (VI) qualification in preschool education, working with children, three years of service
and not employed in 2007: USK čl. 41 st. 2 with čl. 48 st. 4 allows the person to hold the post, state čl. 54 st. 1
requires visoka qualification in preschool education and no exception of st. 2 or st. 3 applies. Cantonal against
state law, no priority clause: genuine. -/
theorem conflict : GenuineConflict uskLaw stateDuty :=
  ⟨witness, collide, unsettled⟩

/-- The same witness under chapter X st. 4 tač. b of the cantonal standards (viša in preschool education). -/
theorem conflict_standards : GenuineConflict uskStandards stateDuty :=
  ⟨witness, collide_standards, unsettled_standards⟩

/-! ## Controls -/

/-- With visoka (VII) qualification in preschool education the state duty is met. -/
theorem no_collision_visoka : ¬ Collide uskLaw stateDuty { witness with level := .visoka } := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun _ => ⟨Or.inl rfl, rfl⟩

/-- More than 20 years of service with viša qualification: excepted by st. 2. -/
theorem no_collision_long_service :
    ¬ Collide uskLaw stateDuty { witness with yearsOfService := 21 } := by
  intro ⟨_, hb, _⟩
  exact hb.2 _ (List.Mem.head _) ⟨by decide, Or.inl rfl⟩

/-- Employed in 2007 with an inappropriate qualification: left to the cantonal transitional period by st. 3. -/
theorem no_collision_incumbent_2007 :
    ¬ Collide uskLaw stateDuty { witness with employedAtFrameworkEntry := true } := by
  intro ⟨_, hb, _⟩
  refine hb.2 _ (List.Mem.tail _ (List.Mem.head _)) ⟨rfl, ?_⟩
  intro ⟨h, _⟩
  rcases h with h | h <;> cases h

end BihLaw.Findings.Bih0263CrossCheck
