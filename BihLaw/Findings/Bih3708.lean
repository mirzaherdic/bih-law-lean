import BihLaw.Defeasible

/-!
# BIH-3708: who decides a dispute between parents on the exercise of parental care (Brčko Porodični zakon) — rejected

Text: Porodični zakon Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 23/07; no amendment found. Formalized in MH-2459.

* čl. 124 st. 3: "U slučaju spora između roditelja o ostvarivanju roditeljskog staranja, odluku donosi Organ starateljstva na čijem području dijete ima
  prebivalište."
* čl. 249 st. 2: "Sporovi iz odnosa roditelja i djece su sporovi o utvrđivanju i osporavanju majčinstva ili očinstva, te sporovi o tome s kojim će
  roditeljem dijete živjeti, načinu održavanja ličnih odnosa i neposrednih kontakata djeteta s drugim roditeljem i o roditeljskom staranju i sporovi o
  izdržavanju djeteta, …", in the part on proceedings before the court (čl. 245 st. 1).
* čl. 275 st. 1: "Odlukom kojom se utvrđuje da brak ne postoji ili se poništava ili razvodi, kojom se utvrđuje majčinstvo ili očinstvo, kao i odlukom
  donesenom u drugim slučajevima odvojenog života roditelja, sud će odlučiti o tome s kojim roditeljem će živjeti maloljetno dijete ili dijete nad
  kojim se ostvaruje roditeljsko staranje nakon punoljetstva."
* čl. 126: "Ako to zahtijevaju promijenjene okolnosti, sud će, po tužbi jednog od roditelja ili na zahtjev Organa starateljstva, donijeti novu odluku o
  staranju o djetetu."

**Čl. 249 st. 2: settled.** Čl. 249 st. 2 is taken to give these disputes to the court, not only to name them (čl. 248 st. 2 and 256 st. 1 have the court
decide them). Every dispute between parents on exercising the care is a dispute on parental care; čl. 249 st. 2 also covers disputes with another person
who keeps the child (čl. 127 st. 2, 'po tužbi'), new decisions (čl. 126) and its other matters. So čl. 124 st. 3 is strictly narrower, in one act,
with no clause against it (`settled`), as in BIH-2099 for the FBiH code. Čl. 125 st. 2 agrees: a parent who objects to a measure of the parent
with whom the child lives turns to the guardianship authority, 'koji će o tome odlučiti'.

**Čl. 275 st. 1 and 126: another subject.** With which parent the child lives is not how the care is exercised. Čl. 249 st. 2 and 278 name residence,
contacts and parental care side by side, and by čl. 125 st. 1 the parent with whom the child lives exercises the care: residence is decided
first, by the court. Čl. 126 replaces an earlier decision on the care when circumstances change. Neither meets čl. 124 st. 3 (`no_collision_275`,
`no_collision_126`).

**What it rests on.** This is an inference, not a clause. Čl. 256 st. 1 ('o drugim sadržajima roditeljskog staranja') counts residence and contacts
among the contents of the care. Were a dispute on residence also one 'o ostvarivanju roditeljskog staranja', čl. 124 st. 3 and 275 st. 1 would collide
and nothing would order them (`conflict_if_residence_is_exercise`). That reading is not taken: it would leave čl. 275 to 277 without the
disputes they are written for.
-/

namespace BihLaw.Findings.Bih3708

open BihLaw

def pz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Porodični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 23/07", article }

/-- What is to be decided. -/
inductive Predmet where
  /-- "o ostvarivanju roditeljskog staranja": how the care is exercised -/
  | ostvarivanjeStaranja
  /-- another question of parental care, as with a third person who keeps the child (čl. 127 st. 2) -/
  | drugoOStaranju
  /-- a new decision on the care because circumstances changed (čl. 126) -/
  | novaOdluka
  /-- "s kojim će roditeljem dijete živjeti" -/
  | saKimZivi
  /-- "načinu održavanja ličnih odnosa i neposrednih kontakata" -/
  | kontakti
  | majcinstvoOcinstvo
  | izdrzavanjeDjeteta
  /-- outside čl. 249 st. 2 -/
  | ostalo
  deriving DecidableEq

structure Slucaj where
  predmet : Predmet
  /-- there is a dispute ("spor") -/
  spor : Bool
  /-- the dispute is "između roditelja" -/
  izmedjuRoditelja : Bool
  /-- the parents live apart, or the decision ends or annuls the marriage or establishes parentage (čl. 275 st. 1) -/
  odvojeniZivot : Bool

/-- Conduct: which body decides. A matter is for the court or for another authority, not for both (law on civil procedure, 28/18, čl. 16 st. 2). -/
inductive Odlucuje where
  | organStarateljstva
  | sud
  deriving DecidableEq

/-- čl. 124 st. 3. Conditions: a dispute, between the parents, on exercising the care. -/
def cl124 : Norm Slucaj Odlucuje :=
  { source := pz "čl. 124 st. 3"
    scope := fun s => s.predmet = .ostvarivanjeStaranja ∧ s.spor = true ∧ s.izmedjuRoditelja = true
    deontic := .duty fun _ o => o = .organStarateljstva }

/-- čl. 249 st. 2. Conditions: a dispute on any matter the paragraph lists, whoever the parties are. -/
def cl249 : Norm Slucaj Odlucuje :=
  { source := pz "čl. 249 st. 2"
    scope := fun s => s.spor = true ∧ s.predmet ≠ .ostalo
    deontic := .duty fun _ o => o = .sud }

/-- čl. 275 st. 1. Conditions: with which parent the child is to live; a decision on the marriage or parentage, or parents who live apart. No dispute is
needed. -/
def cl275 : Norm Slucaj Odlucuje :=
  { source := pz "čl. 275 st. 1"
    scope := fun s => s.predmet = .saKimZivi ∧ s.odvojeniZivot = true
    deontic := .duty fun _ o => o = .sud }

/-- čl. 126. Condition: a new decision on the care, circumstances having changed. -/
def cl126 : Norm Slucaj Odlucuje :=
  { source := pz "čl. 126"
    scope := fun s => s.predmet = .novaOdluka
    deontic := .duty fun _ o => o = .sud }

/-- Taken literally, čl. 124 st. 3 and 249 st. 2 name two bodies for one dispute: parents who disagree on the child's school. -/
theorem collide : Collide cl124 cl249 ⟨.ostvarivanjeStaranja, true, true, false⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Predmet.noConfusion h⟩,
    fun _ h => Odlucuje.noConfusion (h.1.symm.trans h.2)⟩

/-- Strictly narrower: the other case is a dispute with a third person who keeps the child (čl. 127 st. 2). -/
theorem settled : Settled cl124 cl249 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.1, fun k => Predmet.noConfusion (h.1.symm.trans k)⟩,
      ⟨.drugoOStaranju, true, false, false⟩, ⟨rfl, fun h => Predmet.noConfusion h⟩, fun h => Predmet.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem no_collision_275 (s : Slucaj) : ¬ Collide cl124 cl275 s :=
  fun ⟨h, k, _⟩ => Predmet.noConfusion (h.1.1.symm.trans k.1.1)

theorem no_collision_126 (s : Slucaj) : ¬ Collide cl124 cl126 s :=
  fun ⟨h, k, _⟩ => Predmet.noConfusion (h.1.1.symm.trans k.1)

/-- **BIH-3708 is no genuine conflict**, with any of the three provisions on the court. -/
theorem not_genuine : ¬ GenuineConflict cl124 cl249 ∧ ¬ GenuineConflict cl124 cl275 ∧ ¬ GenuineConflict cl124 cl126 :=
  ⟨fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h, fun ⟨s, h⟩ => no_collision_275 s h.1, fun ⟨s, h⟩ => no_collision_126 s h.1⟩

/-! ## The reading not taken -/

/-- čl. 124 st. 3 read as covering disputes on with which parent the child lives too. -/
def cl124Wide : Norm Slucaj Odlucuje :=
  { cl124 with scope := fun s => (s.predmet = .ostvarivanjeStaranja ∨ s.predmet = .saKimZivi) ∧ s.spor = true ∧ s.izmedjuRoditelja = true }

/-- On that reading parents who live apart and dispute where the child lives would have two deciding bodies, and nothing would order them. -/
theorem conflict_if_residence_is_exercise : GenuineConflict cl124Wide cl275 :=
  ⟨⟨.saKimZivi, true, true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ h => Odlucuje.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.ostvarivanjeStaranja, true, true, false⟩) ⟨Or.inl rfl, rfl, rfl⟩ (fun h => Predmet.noConfusion h.1))
      (not_moreSpecific_of (t := ⟨.saKimZivi, false, false, true⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3708
