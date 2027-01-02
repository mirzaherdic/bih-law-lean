import BihLaw.Defeasible

/-!
# BIH-4444, cross-check (MH-3960)

Second formalization, made from the claim and the three acts alone (`docs/method/cross-check.md`).

Decision of Kanton 10, čl. 6 st. 4: 'Uz zahtjev se prilaže slijedeća dokumentacija', among it the certificate of citizenship, the
child's extract from the register of births, the residence registration and the proof from the employment service. FBiH law on
administrative procedure, čl. 158 st. 4: parties may not be asked to obtain certificates and other public documents on facts of
which bodies of administration and institutions with public powers keep official records; the data are obtained ex officio.

Who encloses: the one who files the request. The list has no mark that the body obtains a paper itself, and items f) and g) speak
of papers 'ako zahtjev podnosi otac' or 'skrbnik'. An inference from a passive sentence: `no_collision_if_body_may_enclose` is the
other reading.
-/

namespace BihLaw.Findings.Bih4444CrossCheck

/-- The papers of čl. 6 st. 4 that an unemployed mother needs for her own request. -/
inductive Paper where
  /-- a) 'Uvjerenje o državljanstvu'. -/
  | citizenship
  /-- b) 'Izvod iz matične knjige rođenih za dijete'. -/
  | birthExtract
  /-- c) 'Prijava mjesta prebivališta-boravišta (izdana od MUP-a)'. -/
  | residence
  /-- d) first case: proof that she is in the records of the employment service. -/
  | employmentService
  deriving DecidableEq

structure Request where
  /-- The day of the request, `YYYYMMDD`. -/
  requestedOn : Nat
  /-- The request is filed by the unemployed mother. -/
  filedByMother : Bool
  /-- She is registered with the employment service (item d has other proofs for who is not). -/
  registeredUnemployed : Bool
  /-- A body of administration, or an institution with public powers (law čl. 1 st. 3), bound by the law keeps an official record
  (čl. 169 st. 4) of the fact the paper proves. -/
  officialRecord : Paper → Bool

/-- What the body that handles the request does about each paper. -/
structure Handling where
  /-- It asks the applicant to obtain and enclose the paper. -/
  askedOfApplicant : Paper → Bool
  /-- It obtains the data itself from the record. -/
  obtainedExOfficio : Paper → Bool

def decision (article : String) : Source where
  jurisdiction := .canton "10"
  rank := .bylaw
  act := "Odluka o pravu na novčanu pomoć neuposlenoj rodilji"
  gazette := "Narodne novine Hercegbosanske županije 6/23"
  article := article

def procedureLaw (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o upravnom postupku"
  gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22"
  article := article

/-- The paper is on the list for this applicant. -/
def listed (r : Request) : Paper → Prop
  | .employmentService => r.registeredUnemployed = true
  | _ => True

/-- Decision čl. 6 st. 4 a) to d), in force from 2. 8. 2023. -/
def canton : Norm Request Handling where
  source := decision "čl. 6 st. 4"
  enacted := 20230802
  scope := fun r => 20230802 ≤ r.requestedOn ∧ r.filedByMother = true
  deontic := .duty fun r c => ∀ p, listed r p → c.askedOfApplicant p = true

/-- Procedure law čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju
uvjerenja i druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene
evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti.' So too čl. 14. The law binds the bodies that decide on
the aid: cantonal and municipal bodies (čl. 1 st. 1) and institutions with public powers (st. 3); the decision says so itself
(čl. 6 st. 2), and a canton's further rules of procedure must conform to the law (čl. 1 st. 2). Only a federal law may depart from
it (čl. 2), and the law on support to families has no such rule for this aid (čl. 22 st. 3). -/
def federation : Norm Request Handling where
  source := procedureLaw "čl. 158 st. 4; čl. 14"
  scope := fun r => ∃ p, r.officialRecord p = true
  deontic := .duty fun r c => ∀ p, r.officialRecord p = true →
    c.askedOfApplicant p = false ∧ c.obtainedExOfficio p = true

/-- A mother in Livno, registered with the employment service, asks for the aid on 1. 3. 2025. The child is entered in the register
of births in Livno, an official record (Zakon o matičnim knjigama čl. 2: 'osnovne službene evidencije o ličnim stanjima građana').
Only that record is assumed here. She holds no extract, so she would have to obtain one ('da pribavljaju'). -/
def witness : Request where
  requestedOn := 20250301
  filedByMother := true
  registeredUnemployed := true
  officialRecord := fun p => p = .birthExtract

/-- For every request of a mother with a listed paper on a fact in an official record. -/
theorem conflict_at {r : Request} (hd : 20230802 ≤ r.requestedOn) (hm : r.filedByMother = true) {p : Paper}
    (hl : listed r p) (ho : r.officialRecord p = true) : GenuineConflictAt canton federation r := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hd, hm⟩, Norm.applies_of_no_exceptions rfl ⟨p, ho⟩, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  intro c ⟨h1, h2⟩
  exact Bool.noConfusion ((h1 p hl).symm.trans (h2 p ho).1)

/-- The mother of `witness` has to enclose the child's extract from the register of births under the decision; the law forbids to
ask her for it, and the body has to obtain the data itself. -/
theorem conflict : GenuineConflict canton federation :=
  ⟨witness, conflict_at (p := .birthExtract) (by decide) rfl trivial rfl⟩

/-- Zakon o matičnim knjigama čl. 6 st. 3: bodies that decide on rights of citizens and need facts from the registers 'dužni su
dokaz o tim činjenicama i podacima pribaviti po službenoj dužnosti od organa uprave općine i grada nadležnog za matične knjige'.
It orders the body to obtain the proof and has no words on what may be asked of the party, so that duty alone is kept also by a body
that does both; the ban stands in the procedure law. -/
def registers : Norm Request Handling where
  source := { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
              gazette := "Službene novine Federacije BiH 37/12, 80/14, 96/16 (presuda Ustavnog suda FBiH U-8/16)", article := "čl. 6 st. 3" }
  scope := fun r => r.officialRecord .birthExtract = true
  deontic := .duty fun _ c => c.obtainedExOfficio .birthExtract = true

theorem registers_alone_do_not_collide (r : Request) : ¬ Collide canton registers r :=
  fun h => h.2.2 ⟨fun _ => true, fun _ => true⟩ ⟨fun _ _ => rfl, rfl⟩

/-- Control: where no listed paper is on a fact in an official record, nothing collides. -/
theorem no_collision_without_records {r : Request} (h : ∀ p, r.officialRecord p = false) :
    ¬ Collide canton federation r := by
  intro ⟨_, h2, _⟩
  obtain ⟨p, hp⟩ := h2.1
  exact Bool.noConfusion ((h p).symm.trans hp)

/-- The reading not taken: 'se prilaže' leaves open who encloses, so that the body may put the paper in the file itself. -/
def cantonPassive : Norm Request Handling :=
  { canton with deontic := .duty fun r c => ∀ p, listed r p → c.askedOfApplicant p = true ∨ c.obtainedExOfficio p = true }

theorem no_collision_if_body_may_enclose (r : Request) : ¬ Collide cantonPassive federation r :=
  fun h => h.2.2 ⟨fun _ => false, fun _ => true⟩ ⟨fun _ _ => Or.inr rfl, fun _ _ => ⟨rfl, rfl⟩⟩

/-- The reading not taken: čl. 6 st. 2 ('primjenjuju se odredbe Zakona o upravnom postupku') makes st. 4 give way to that law. It
has no words on contrary rules ('ako … nije drugačije'), and st. 4 would keep no paper on a fact in the records, which most of its
items are; it is read as naming the law for what the decision does not regulate. -/
def cantonYielding : Norm Request Handling :=
  { canton with yields := fun src => src.act = (procedureLaw "").act }

theorem settled_if_reference_yields : Settled federation cantonYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, canton, cantonYielding, federation, procedureLaw, decision])
  | posterior => exact absurd hp.1 (by simp [SameOrder, canton, cantonYielding, federation, procedureLaw, decision])
  | superior =>
    obtain ⟨h | h | h, _⟩ := hp
    · exact absurd h.1 (by simp [SameOrder, canton, cantonYielding, federation, procedureLaw, decision])
    · exact absurd h.1 (by simp [canton, cantonYielding, decision])
    · exact h
  | express =>
    rcases hp with hp | hp
    · exact hp
    · exact hp.1

end BihLaw.Findings.Bih4444CrossCheck
