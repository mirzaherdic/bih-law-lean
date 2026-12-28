import BihLaw.Defeasible

/-!
# BIH-3032, blind cross-check (MH-2766)

Independent second formalization, from the claim and the corpus text only. The rulebook has each record of the central register of
personal numbers hold data on full adoption. The law on the number says which data the register holds and does not name adoption, and
the state data protection law has an authority process data only on a ground laid down by a law.

Whether the law on the Agency (čl. 21 tač. b), which lets the Council of Ministers define the 'sadržaj evidencije', lengthens the list
and is that ground, no clause decides: `Reading` has both, and both results are proved.
-/

namespace BihLaw.Findings.Bih3032CrossCheck

/-- The rulebook on the content and keeping of the registers, at the article given. -/
def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o sadržaju i načinu vođenja evidencija"
    gazette := "Službeni glasnik BiH 55/15"
    article }

/-- The state Zakon o jedinstvenom matičnom broju, at the article given. -/
def number (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o jedinstvenom matičnom broju"
    gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15"
    article }

/-- The state Zakon o zaštiti ličnih podataka, at the article given. -/
def data (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o zaštiti ličnih podataka"
    gazette := "Službeni glasnik BiH 12/25"
    article }

/-- The state law on the Agency, at the article given. -/
def agency (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 56/08"
    article }

/-- How the law on the Agency čl. 21 tač. b stands to the list and to čl. 8 st. 2 of the data law.

`ownList`: čl. 22 of the law on the number says itself what the register holds; the Council orders the content within the laws, and a law
that leaves the kinds of data to a bylaw does not lay down the ground (data law čl. 8 st. 3: that law prescribes 'vrste podataka koji se
obrađuju').

`delegated`: čl. 21 tač. b gives the Council the content of 'sve evidencije utvrđene članom 20.', this register among them; čl. 1 st. 2 of
the law on the number has data processed also under the law on the Agency; and its čl. 29 has decisions on full adoption
sent to the body that keeps the local register. -/
inductive Reading where
  | ownList | delegated
  deriving DecidableEq

/-- Kinds of data: the nineteen of čl. 15 of the law on the number, the number itself (čl. 22), and full adoption. -/
inductive Item where
  | ime | prezime | djevojackoPrezime | imeRoditelja | prezimeRoditelja | spol | datumRodjenja | mjestoRodjenja | opcinaRodjenja
  | drzavaRodjenja | postanskiBroj | adresa | entitet | kanton | drzavljanstvo | promjenaImena | prethodniJmb | promjenaSpola | statusJmb
  | dodijeljeniJmb | potpunoUsvojenje
  deriving DecidableEq

/-- Čl. 22 with čl. 15: 'sadrže lične podatke navedene u članu 15. ovog zakona, kao i dodijeljene JMB'. -/
def listed : List Item :=
  [.ime, .prezime, .djevojackoPrezime, .imeRoditelja, .prezimeRoditelja, .spol, .datumRodjenja, .mjestoRodjenja, .opcinaRodjenja,
   .drzavaRodjenja, .postanskiBroj, .adresa, .entitet, .kanton, .drzavljanstvo, .promjenaImena, .prethodniJmb, .promjenaSpola,
   .statusJmb, .dodijeljeniJmb]

/-- One person's record in the central register, and the entry to be made in it. -/
structure Situation where
  /-- the register is the central one kept by the Agency (law on the number čl. 21 st. 1; rulebook čl. 2 to 5) -/
  centralRegister : Bool
  /-- the person has a personal number -/
  hasNumber : Bool
  /-- the person has been fully adopted, by a final decision -/
  fullyAdopted : Bool
  /-- data law čl. 8 st. 1 tač. a -/
  consent : Bool
  /-- data law čl. 8 st. 1 tač. b -/
  contract : Bool
  /-- data law čl. 8 st. 1 tač. d -/
  vitalInterest : Bool
  /-- data law čl. 5 st. 3: a competent authority processes for the purposes of crime and public security -/
  crimePurpose : Bool
  /-- data law čl. 116 st. 2 -/
  begunBefore : Bool
  /-- day of the entry, `YYYYMMDD` -/
  date : Nat

/-- The data the Agency puts in the record. -/
structure Conduct where
  records : Item → Bool

/-- Rulebook čl. 4 tač. t: 'Svaki zapis ove evidencije sadrži sljedeće podatke: … podaci o potpunom usvojenju'. Without an adoption there is
nothing to enter, so the adoption is a condition. In force 21 July 2015. -/
def adoptionEntry : Norm Situation Conduct where
  source := rulebook "čl. 4 tač. t"
  enacted := 20150721
  scope s := s.centralRegister = true ∧ s.hasNumber = true ∧ s.fullyAdopted = true ∧ 20150721 ≤ s.date
  deontic := .duty fun _ c => c.records .potpunoUsvojenje = true

/-- Law on the number čl. 22: 'Centralna, entitetska i lokalne evidencije sadrže lične podatke navedene u članu 15. ovog zakona, kao i
dodijeljene JMB', read as the whole content. On the reading `delegated` the law on the Agency lets the Council add to it. -/
def closedList (r : Reading) : Norm Situation Conduct where
  source := number "čl. 22, čl. 15"
  enacted := 20020328
  scope s := s.centralRegister = true ∧ s.hasNumber = true
  exceptions := [{ source := agency "čl. 21 tač. b", holds := fun _ => r = .delegated }]
  deontic := .duty fun _ c => ∀ i, c.records i = true → i ∈ listed

/-- Data law čl. 8 st. 1 and 2: processing is lawful only on one of the grounds of st. 1; those of tač. c and e (a legal duty, a task in the
public interest) are 'utvrđuje se zakonima'. Tač. f is closed to public bodies. The law binds whoever processes, controller or processor.
Applied from 5 October 2025 (čl. 120). -/
def lawfulGround (r : Reading) : Norm Situation Conduct where
  source := data "čl. 8 st. 1, čl. 8 st. 2"
  enacted := 20250308
  scope s := s.centralRegister = true ∧ 20251005 ≤ s.date
  exceptions :=
    [ { source := data "čl. 5 st. 3", holds := fun s => s.crimePurpose = true }
    , { source := data "čl. 116 st. 2", holds := fun s => s.begunBefore = true ∧ s.date ≤ 20270308 } ]
  deontic := .duty fun s c => c.records .potpunoUsvojenje = true →
    s.consent = true ∨ s.contract = true ∨ s.vitalInterest = true ∨ r = .delegated

/-- In November 2026 a child fully adopted that autumn gets a new number, and the Agency makes the record. Nobody has consented. -/
def witness : Situation :=
  { centralRegister := true, hasNumber := true, fullyAdopted := true, consent := false, contract := false, vitalInterest := false
    crimePurpose := false, begunBefore := false, date := 20261116 }

theorem adoptionEntry_applies : adoptionEntry.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [adoptionEntry, witness])

/-- The witness falls under both: the rulebook has the adoption entered, and the law's list has no place for it. It rests on the reading
`ownList`. -/
theorem conflict : GenuineConflict adoptionEntry (closedList .ownList) := by
  refine ⟨witness, ⟨adoptionEntry_applies, ⟨by simp [closedList, witness], by simp [closedList]⟩, ?_⟩,
    unsettled_of_rank_ne (by simp [adoptionEntry, closedList, rulebook, number]) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  exact absurd (h2 _ h1) (by decide)

/-- The same witness against the data protection law: no ground of čl. 8 st. 1 is there, on the same reading. -/
theorem conflict_dataLaw : GenuineConflict adoptionEntry (lawfulGround .ownList) := by
  refine ⟨witness, ⟨adoptionEntry_applies, ⟨by simp [lawfulGround, witness], by simp [lawfulGround, witness]⟩, ?_⟩,
    unsettled_of_rank_ne (by simp [adoptionEntry, lawfulGround, rulebook, data]) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have := h2 h1
  simp [witness] at this

/-- Control: if the law on the Agency lets the Council lengthen the list, nothing collides with čl. 22 … -/
theorem no_conflict_if_delegated : ¬ GenuineConflict adoptionEntry (closedList .delegated) := by
  rintro ⟨s, h, _⟩
  exact not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, rfl⟩ h

/-- … nor with čl. 8 of the data protection law. -/
theorem no_conflict_dataLaw_if_delegated : ¬ GenuineConflict adoptionEntry (lawfulGround .delegated) := by
  rintro ⟨s, ⟨_, _, h⟩, _⟩
  exact h ⟨fun _ => true⟩ ⟨rfl, fun _ => Or.inr (Or.inr (Or.inr rfl))⟩

/-- Control: a list that only says what must be there, and forbids nothing more, is met together with the rulebook by recording all. -/
theorem no_clash_if_minimum : ∃ c : Conduct, c.records .potpunoUsvojenje = true ∧ ∀ i ∈ listed, c.records i = true :=
  ⟨⟨fun _ => true⟩, rfl, fun _ _ => rfl⟩

end BihLaw.Findings.Bih3032CrossCheck
