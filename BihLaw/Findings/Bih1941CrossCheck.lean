import BihLaw.Defeasible

/-!
# BIH-1941, second formalization (MH-1746): who brings the parents' certificate of citizenship?

Written without sight of the first module, from the claim in MH-1746 and the texts in `corpus/fbih/`: the rulebook on entering
the citizenship of the Federation (85/16, 38/22, 26/25) čl. 1–17, 38, 42, 45, 47, 51–54, 57, 60, 74; Zakon o matičnim knjigama
(ZMK, 37/12, 80/14) čl. 1–22, 39, 42, 48, 54, 68; Zakon o državljanstvu Federacije (34/16), whole; Zakon o upravnom postupku čl. 14, 134.

* **Rulebook čl. 15 st. 1**: "Za sticanje državljanstva Federacije na osnovu člana 5. stav (1) Zakona (po osnovu porijekla),
  podnosilac prijave odnosno zahtjeva (u daljnjem tekstu: stranka) dužan je uz prijavu odnosno zahtjev priložiti i to: a) …
  uvjerenje o državljanstvu Federacije za oba roditelja …". Each of tač. a–f asks for that certificate, for one parent or both.
* **Rulebook čl. 52**: "Uz zahtjev za naknadni upis … za lica koja državljanstvo Federacije stiču po osnovu čl.: 5., 6. i 7. Zakona,
  stranka je dužna priložiti odgovarajuću dokumentaciju utvrđenu u članu 15. …". So the same duty holds for a later entry.
* **ZMK čl. 6 st. 2**: "Kada organ uprave općine i grada nadležan za matične knjige ili organi unutrašnjih poslova kantona i
  Federacije rješavaju po zahtjevu građana radi utvrđivanja činjenica i podataka koji se vode u matičnim knjigama (redovan ili
  naknadni upis), dužni su dokaz o tim činjenicama ili podacima pribaviti po službenoj dužnosti od organa uprave općine i grada
  koji vodi matične knjige o tim podacima …".

**Readings.**

* The certificate proves a fact from the registers: it is issued by the registry from the birth register or the register of
  citizens (34/16 čl. 40, 43 st. 1). The other enclosures of čl. 15 (statements of the parents, foreign extracts, certificates of
  Republika Srpska, the notice of birth) are not data of a registry of the Federation and are not modelled.
* 'Dužni su … pribaviti po službenoj dužnosti' puts the obtaining on the body **instead of** the party (so read for čl. 6 st. 3 in
  BIH-1701). On the reading not taken, by which the body obtains the proof and the party brings it too, nothing collides
  (`no_collision_if_cumulative`).
* No clause orders the two. Rulebook čl. 2 ('u skladu sa … drugim propisima kojima se uređuje pitanje upisa činjenice
  državljanstva') and čl. 4 st. 1 ('dokaza koje pribavljaju u skladu sa propisima iz člana 2.') tie it to the law on registers but
  do not say that čl. 15 gives way. As a bylaw it is below the law in any case, which decides what to apply and leaves the defect.
-/

namespace BihLaw.Findings.Bih1941CrossCheck

/-- The ground of the request, in Zakon o državljanstvu Federacije. -/
inductive Ground where
  /-- čl. 5 st. 1: descent -/
  | descent
  /-- any other ground -/
  | other
  deriving DecidableEq

/-- ZMK čl. 6 st. 2: 'redovan ili naknadni upis'. -/
inductive Entry where
  | regular
  | later
  deriving DecidableEq

inductive Body where
  /-- 'organ uprave općine i grada nadležan za matične knjige' -/
  | registry
  /-- 'organi unutrašnjih poslova kantona i Federacije' -/
  | interior
  | other
  deriving DecidableEq

/-- A request to have the citizenship of the Federation entered. -/
structure Request where
  ground : Ground
  entry : Entry
  decidedBy : Body
  /-- the parents' citizenship is entered in registers kept by a municipality or city of the Federation -/
  parentsInRegisters : Bool

/-- How the certificate of the parents' citizenship gets into the file. The two are independent. -/
structure Handling where
  /-- the party has to enclose it -/
  partyEncloses : Bool
  /-- the body obtains it from the registry that keeps the register -/
  bodyObtains : Bool

/-- Rulebook čl. 15 st. 1 with čl. 52: a request on the ground of descent, for a regular or a later entry; the party
encloses the parents' certificate. No exception is written. In force 29. 10. 2016. -/
def enclose : Norm Request Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw
        act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana"
        gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25"
        article := "čl. 15 st. 1; čl. 52" }
    enacted := 20161029
    scope := fun s => s.ground = .descent
    deontic := .duty fun _ c => c.partyEncloses = true }

/-- ZMK čl. 6 st. 2: the registry or an interior body decides on a citizen's request for an entry, and the data are in the
registers; it obtains the proof itself and does not leave that to the party. In force 11. 5. 2012. -/
def obtain_ : Norm Request Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama"
        gazette := "Službene novine Federacije BiH 37/12, 80/14", article := "čl. 6 st. 2" }
    enacted := 20120511
    scope := fun s => (s.decidedBy = .registry ∨ s.decidedBy = .interior) ∧ s.parentsInRegisters = true
    deontic := .duty fun _ c => c.bodyObtains = true ∧ c.partyEncloses = false }

/-- Wherever both govern, for a regular entry or a later one, no handling honours both. -/
theorem collide_of_applies {s : Request} (h₁ : enclose.applies s) (h₂ : obtain_.applies s) :
    Collide enclose obtain_ s :=
  ⟨h₁, h₂, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2.2)⟩

theorem unsettled : ¬ Settled enclose obtain_ ∧ ¬ Settled obtain_ enclose :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Parents, both entered as citizens of the Federation in its registers, ask the registry to enter the citizenship of their
child (čl. 5 st. 1 tač. a). -/
def witness : Request := ⟨.descent, .regular, .registry, true⟩

/-- **Rulebook čl. 15 st. 1 against ZMK čl. 6 st. 2.** The rulebook has the parents enclose the certificates of their
citizenship; the law has the registry obtain the proof of that same register fact ex officio. -/
theorem conflict : GenuineConflict enclose obtain_ :=
  ⟨witness, collide_of_applies (Norm.applies_of_no_exceptions rfl rfl)
    (Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩), unsettled⟩

/-- The same for a later entry (čl. 52). -/
theorem conflict_later : GenuineConflictAt enclose obtain_ { witness with entry := .later } :=
  ⟨collide_of_applies (Norm.applies_of_no_exceptions rfl rfl)
    (Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩), unsettled⟩

/-- The law is the one to apply. -/
theorem law_prevails : PrevailsBy .superior obtain_ enclose :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-! ## Controls -/

/-- The reading not taken: the body obtains the proof and may ask the party for it as well. -/
def obtainToo : Norm Request Handling :=
  { obtain_ with deontic := .duty fun _ c => c.bodyObtains = true }

theorem no_collision_if_cumulative (s : Request) : ¬ Collide enclose obtainToo s :=
  fun h => h.2.2 ⟨true, true⟩ ⟨rfl, rfl⟩

/-- Data that no registry of the Federation keeps are outside čl. 6 st. 2. -/
theorem no_collision_outside_registers (s : Request) (h : s.parentsInRegisters = false) :
    ¬ Collide enclose obtain_ s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

end BihLaw.Findings.Bih1941CrossCheck
