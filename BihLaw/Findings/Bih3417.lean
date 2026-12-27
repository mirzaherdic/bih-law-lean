import BihLaw.Findings.Bih3415

/-!
# BIH-3417: importer who will not let the customs authority check documents after release of the goods: 2 % of turnover, at least 10.000 KM (ZPIO čl. 121 st. 3 tač. a, st. 4) vs 1.000 to 3.000 KM (ZCP čl. 20 st. 1 tač. b): settled for ZCP

Formalized in MH-2419. **Rejected**, on two grounds. The texts of čl. 2 st. 2, 103 and 108 are in `BihLaw/Findings/Bih3415.lean`.

* ZPIO čl. 121 st. 1: 'Teški prekršaj indirektnih poreza je otpor, opstrukcija ili neopravdani izgovor ili odbijanje poštovanja radnji UIO.' St. 2: any act or omission 'kako bi odgodio,
  spriječio ili ometao bilo koju radnju UIO a u vezi s poštovanjem obaveza indirektnih poreza'. St. 3 tač. a: 'neolakšavanje provjere dokumenata, … faktura, … i svakog drugog podatka
  koji je značajan za indirektni porez'. St. 4: '2% od prethodnog godišnjeg prometa prekršioca s minimumom od 10.000 KM i maksimumom od 500.000 KM'.
* ZCP čl. 20 st. 1: '… od 1.000,00 KM do 3.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako: b) nakon puštanja robe deklarantu ne dopusti naknadni pregled dokumenata
  ili pregled robe carinskom organu (član 92. ZCPBiH)'.
* ZPIO čl. 6: 'U smislu ovog zakona, pojam "indirektni porezi" odnosi se na uvozne i izvozne dažbine kada se isključivo navedu, akcize, porez na dodatu vrijednost, putarinu i sve druge
  poreze na državnom nivou …'

**Čl. 108 st. 3** settles the pair even if čl. 121 reached import duties (`settled`).

**Čl. 6**: in this law 'indirektni porezi' covers import and export duties only where they are named. Čl. 121 does not name them, unlike čl. 103 st. 1, 116 st. 1, 119 st. 1 and 129. So a
check that concerns import duties is outside it, and nothing collides (`no_collision_by_cl6`). 'Isključivo' is an odd word for this; the wider definition of the law on the system (čl. 1)
is made for that law ('U smislu ovog zakona').

A refusal that also stops a check of value added tax breaches a second rule, a misdemeanour of its own (ZPIO čl. 109 st. 2); it is not modelled.
-/

namespace BihLaw.Findings.Bih3417

open BihLaw BihLaw.Findings.Bih3415

/-- What the Authority's action is about. -/
inductive Matter where
  /-- the check of a customs declaration after release (Zakon o carinskoj politici čl. 92 st. 2) -/
  | declarationAfterRelease
  /-- another action on import or export duties -/
  | otherCustoms
  /-- value added tax, excise, road charge or another tax of čl. 6 -/
  | otherIndirectTax
  deriving DecidableEq, Repr

structure Case where
  offender : Offender
  matter : Matter
  /-- The Authority's officers are not allowed to check the documents. -/
  refusesDocuments : Bool
  /-- Another obstruction of čl. 121 st. 3 (a summons ignored, officers kept out). -/
  otherObstruction : Bool
  /-- 'prethodni godišnji promet prekršioca', in KM -/
  turnover : Nat
  /-- ZPIO čl. 104 st. 2, 3. -/
  excused : Bool
  deriving Repr

/-- ZPIO čl. 121 st. 1 to 3, read as widely as the candidate did: every matter, import duties included. Conditions: obstruction; not excused. -/
def scope121 (c : Case) : Prop := (c.refusesDocuments = true ∨ c.otherObstruction = true) ∧ c.excused = false

/-- ZCP čl. 20 st. 1 tač. b. Conditions: legal or other person; goods released; the later check of documents not allowed. -/
def scope20 (c : Case) : Prop := c.offender = .legalPerson ∧ c.matter = .declarationAfterRelease ∧ c.refusesDocuments = true

/-- 2 % of the turnover, at least 10.000 and at most 500.000 KM. Čl. 112 asks for full cooperation and does not help who obstructs. -/
def fine121 (c : Case) (f : FineKM) : Prop := f = min 500000 (max 10000 (c.turnover * 2 / 100))

def zpio : Norm Case FineKM := zpioFine "čl. 121 st. 4" scope121 fine121
def zcp : Norm Case FineKM := zcpFine "čl. 20 st. 1 tač. b" scope20 1000 3000

/-- The rejection, by čl. 108 st. 3. -/
theorem settled : Settled zcp zpio :=
  settled_by_cl108 (t := ⟨.legalPerson, .otherIndirectTax, true, false, 0, false⟩)
    ⟨Or.inl rfl, rfl⟩ (fun h => Matter.noConfusion h.2.1)

theorem not_genuine : ¬ GenuineConflict zcp zpio := not_genuine_of_cl108 settled

/-- Čl. 121 with the definition of čl. 6: import and export duties are not named. -/
def zpioCl6 : Norm Case FineKM := zpioFine "čl. 121 st. 4" (fun c => scope121 c ∧ c.matter = .otherIndirectTax) fine121

/-- The second ground, by čl. 6 alone (čl. 108 st. 3 left out): no case falls under both. -/
theorem no_collision_by_cl6 (c : Case) : ¬ Collide zcp (withoutCl108 zpioCl6) c :=
  fun h => Matter.noConfusion (h.1.1.2.1.symm.trans h.2.1.1.2)

/-- A firm refuses the officers the invoices they need to check the declared value after release; its turnover is 1.000.000 KM. -/
def witness : Case := ⟨.legalPerson, .declarationAfterRelease, true, false, 1000000, false⟩

/-- Reading not taken: neither čl. 6 nor čl. 108 st. 3 takes the case out. 20.000 KM against at most 3.000 KM. -/
theorem conflict_if_no_cl6_no_cl108 : GenuineConflict zcp (withoutCl108 zpio) :=
  genuine_without_cl108 (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
      fun f ⟨h, h'⟩ => by
        have h' : f = 20000 := h'
        subst h'
        exact absurd h.2 (by decide : ¬ 20000 ≤ 3000)⟩

/-- The same reading, with čl. 103 st. 3. -/
theorem no_conflict_if_gravest_rule : ¬ GenuineConflict (underGravestRule (withoutCl108 zpio) zcp) (withoutCl108 zpio) :=
  no_conflict_if_gravest _ _

end BihLaw.Findings.Bih3417
