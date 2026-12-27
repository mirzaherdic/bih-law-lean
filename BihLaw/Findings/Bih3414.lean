import BihLaw.Findings.Bih3405

/-!
# BIH-3414: refusal to unload declared goods for customs inspection: 500 to 7.000 KM (state Zakon o carinskim prekršajima čl. 18 st. 1 tač. h) vs 1.000 to 3.000 KM (čl. 20 st. 1 tač. a)

Formalized in MH-2418. Fine ranges, the reading of ZPIO čl. 103 st. 3 (it does not reach the courts in these cases) and the controls are those of `BihLaw.Findings.Bih3405`.

**Text**: Zakon o carinskim prekršajima Bosne i Hercegovine, Službeni glasnik BiH 28/22.
* čl. 18 st. 1 tač. h: 'Novčanom kaznom u iznosu od 500,00 KM do 7.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako: … za potrebe obavljanja pregleda robe i prijevoznih
  sredstava kojima se ona prevozi ne istovari ili ne raspakira robu nakon što je to od njega zatražio carinski organ (član 57. ZCPBiH)'.
* čl. 20 st. 1 tač. a: 'Novčanom kaznom u iznosu od 1.000,00 KM do 3.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako: a) nakon prijave robe carinskom organu ne omogući
  pregled robe, uzimanje uzoraka ili na drugi način onemogući određivanje carinskog postupka ili namjene (član 80. ZCPBiH)'.

Zakon o carinskoj politici u Bosni i Hercegovini, Službeni glasnik BiH 58/15.
* čl. 57 st. 3: 'Carinski organ može, radi pregleda robe ili prijevoznog sredstva kojim se roba prevozi, u svakom trenutku zahtijevati da se roba istovari i raspakuje.' 'U svakom
  trenutku': so also after the declaration.
* čl. 80 tač. b: 'Carinski ured može, radi provjere prihvaćene carinske deklaracije: … pregledati robu i uzeti uzorke …'.

**One misdemeanour (a weak point).** One refusal stops one inspection of the same goods. Against: the points cite two articles (57, 80). Read as breaches of two rules they are two
misdemeanours: `no_collision_if_two`.

**Specialis.** Čl. 18 also covers goods not yet declared and the inspection of the vehicle, čl. 20 other ways of stopping an inspection: the conditions cross. If čl. 20 covered every inspection
at any time, čl. 18 would be narrower and prevail (`settled_if_cl20_covers_every_inspection`); its words 'nakon prijave robe' and 'pregled robe' say otherwise.
-/

namespace BihLaw.Findings.Bih3414

open BihLaw BihLaw.Findings.Bih3405

inductive Inspected where
  | goods
  | vehicle
  deriving DecidableEq, Repr

inductive Hindrance where
  /-- The customs authority asked for the goods to be unloaded or unpacked, and they were not. -/
  | notUnloaded
  /-- For example, the room with the goods is kept locked. -/
  | otherWay
  deriving DecidableEq, Repr

/-- An inspection by the customs authority that someone hinders. -/
structure Case where
  /-- The offender is a legal person or 'drugo lice'. -/
  legalOrOther : Bool
  /-- The goods have been declared to the customs authority. -/
  declared : Bool
  inspected : Inspected
  hindrance : Hindrance
  deriving Repr

/-- Čl. 18 st. 1 tač. h (quoted above): the inspection of goods or of the vehicle. -/
def scope18 (c : Case) : Prop := c.legalOrOther = true ∧ c.hindrance = .notUnloaded
/-- Čl. 20 st. 1 tač. a (quoted above), the limb on the inspection of goods. -/
def scope20 (c : Case) : Prop := c.legalOrOther = true ∧ c.declared = true ∧ c.inspected = .goods

def cl18 : Norm Case FineKM := mayFine "čl. 18 st. 1 tač. h" scope18 500 7000
def cl20 : Norm Case FineKM := mustFine "čl. 20 st. 1 tač. a" scope20 1000 3000

def witness : Case := { legalOrOther := true, declared := true, inspected := .goods, hindrance := .notUnloaded }

theorem collide : Collide cl18 cl20 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    5000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: a firm has declared goods; to check the declaration the customs office asks it to unload and unpack them, and it refuses, so the goods cannot be inspected. Čl. 18
allows 5.000 KM, čl. 20 no more than 3.000 KM. -/
theorem conflict : GenuineConflict cl18 cl20 :=
  genuine_of_crossing (t := { witness with declared := false }) (u := { witness with hindrance := .otherWay }) collide rfl
    ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1) ⟨rfl, rfl, rfl⟩ (fun h => Hindrance.noConfusion h.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- At the lower end: čl. 18 allows 700 KM, čl. 20 no less than 1.000 KM (no mitigating circumstances supposed). -/
theorem conflict_lower : GenuineConflict cl18 cl20 :=
  genuine_of_crossing (s := witness) (t := { witness with declared := false }) (u := { witness with hindrance := .otherWay })
    ⟨collide.1, collide.2.1, 700, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩ rfl
    ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1) ⟨rfl, rfl, rfl⟩ (fun h => Hindrance.noConfusion h.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: ZPIO čl. 103 st. 3 binds the courts. Čl. 18 has the higher ceiling, so čl. 20 gives way. -/
theorem no_conflict_gravest : ¬ GenuineConflict cl18 (underGravestRule cl18 cl20) := no_conflict_if_gravest_rule _ _

/-- Reading not taken: two misdemeanours, each range bounding its own fine. -/
theorem no_collision_if_two (c : Case) :
    ¬ Collide (mayFineIfTwo "čl. 18 st. 1 tač. h" scope18 true 500 7000) (mustFineIfTwo "čl. 20 st. 1 tač. a" scope20 false 1000 3000) c :=
  permission_if_two c

/-- Čl. 20 as if it covered every inspection, of goods or vehicle, before or after the declaration. -/
def cl20Every : Norm Case FineKM := mustFine "čl. 20 st. 1 tač. a" (fun c => c.legalOrOther = true) 1000 3000

/-- On that reading čl. 18 is strictly narrower and prevails. -/
theorem settled_if_cl20_covers_every_inspection : Settled cl18 cl20Every :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { witness with hindrance := .otherWay }, rfl, fun h => Hindrance.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3414
