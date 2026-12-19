import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0507: aviation petrol imported for a piston-engine aircraft that flies in international traffic: exempt from excise (Zakon o akcizama u BiH čl. 30 st. 1 tač. f) vs not exempt, the exemption covering only fuel for jet-engine aircraft (Pravilnik o primjeni Zakona o akcizama u BiH čl. 44 st. 1, a contrario)

Bosnia and Herzegovina: Zakon o akcizama u Bosni i Hercegovini (Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22;
the Parliamentary Assembly's unofficial consolidation of August 2022; the act lists of the gazette show no later
amendment) and the Indirect Taxation Authority Governing Board's Pravilnik o primjeni Zakona o akcizama u Bosni i
Hercegovini (Službeni glasnik BiH 50/09, 80/11, 48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22; 50/09 with the eight
amending rulebooks applied by `scripts/corpus/tax_bylaws.py`). Formalized in MH-604.

Dates. Rulebook čl. 44 is the 50/09 text: no amending rulebook names it (the edit list
`scripts/corpus/amendments/state-pravilnik-o-primjeni-zakona-o-akcizama-u-bosni-i-hercegovini.json`). Čl. 3 was
replaced whole by 48/12 čl. 2, which wrote st. 1 tač. c ('motorni benzin za avione … 2710 12 31 00'); 3/21 čl. 1 changed
only tač. a and b. The law's čl. 30 is the consolidation's text; nothing amended the law after 50/22. The witness is in
2026, when all of these govern.

The texts.
* Law čl. 30 st. 1: 'Od plaćanja akciza oslobođeni su sljedeći akcizni proizvodi: … f) gorivo za avione i brodove u
  međunarodnom saobraćaju;'. St. 2: 'Upravni odbor propisat će pravilnikom postupak po kojem se ostvaruju prava na
  oslobađanja iz stava (1) ovog člana.' Law čl. 43 (the rulebook's legal basis in its preamble): 'Upravni odbor donijet
  će pravilnik o primjeni ovog zakona …'. No other article of the law limits tač. f.
* Law čl. 4 st. 1–2 and čl. 5 tač. a: the import of 'naftni derivati', among them 'motorni benzini, uključujući i
  bezolovni, nezavisno od oktanske vrijednosti i komercijalnog naziva', is taxed; čl. 12 st. 1: the importer is the
  taxpayer.
* Rulebook čl. 3 st. 1: 'Motornim benzinom, u smislu člana 5. tačka a) Zakona smatra se: … b) goriva za mlazne motore
  benzinskog tipa, … c) motorni benzin za avione koji se svrstava u okviru tarifne oznake 2710 12 31 00 CT BiH,'.
* Rulebook čl. 44 st. 1: 'Oslobađanje od plaćanja akcize iz člana 30. stav (1) tačka f) Zakona, odnosi se na gorivo za
  avione na mlazne motore koje porezni obveznik prodaje neposredno krajnjem korisniku (vlasniku) za avio svrhe u
  međunarodnom saobraćaju, odnosno uvoznik uvozi za sebe radi neposrednog korištenja u avio svrhe ili za korisnika
  (vlasnika) koji to gorivo neposredno koristi u avio svrhe u međunarodnom saobraćaju, kao i snabdijevanjem brodova
  gorivom koji se koriste za plovidbu u međunarodnom saobraćaju.' St. 2: the taxpayer may use the exemption if it holds
  a document of the supply and the owner's statement that the fuel will be used in international traffic.

Readings the proof rests on.
* **'odnosi se na' (`Reading`).** Read as limiting (`Reading.limits`): the exemption covers jet fuel and no other
  aircraft fuel, so aviation petrol for a piston engine is taxed under the law's general rule. The rulebook itself
  supports it: the article just before, čl. 43 st. 1, says the exemption of tač. e 'odnosi se **i** na' further products
  where it widens, and čl. 44 st. 1 has no 'i'; and the paragraph goes on to name the users, the channel and the purpose
  exhaustively. Read as describing the usual case (`Reading.describes`), the paragraph says nothing about other aircraft
  fuel, and nothing collides (`no_collision_on_describes`). The module proves the conflict on `Reading.limits`.
* The law's 'gorivo za avione' is all fuel for aircraft: the law does not distinguish engines, and the rulebook's own
  čl. 3 st. 1 tač. c calls aviation petrol 'motorni benzin za avione'. The exemption is a right of the taxpayer not to
  pay excise on that fuel (a permission). Čl. 30 st. 2 lets the rulebook set the procedure ('postupak'), and čl. 44 st. 2
  (documents) is procedure; a list of the fuels exempted is not.
* The rulebook's channel and documents (sale or import directly for the user, the supply document and the owner's
  statement) are put into its prohibition's conditions, so the model asserts nothing the rulebook does not, and the
  witness meets them.

Modelling choices.
* Situation: one quantity of excise goods the importer imports (law čl. 4 st. 1, čl. 12 st. 1); whether it is a
  petroleum product of law čl. 5 (an excise product); whether it is fuel for aircraft; whether it is fuel for jet-engine
  aircraft; whether the aircraft uses it in international traffic; whether it is imported directly for the user's own
  use in aviation (rulebook čl. 44 st. 1's channel); whether the importer holds the supply document and the owner's
  statement (st. 2). Conduct: whether excise is charged and paid on it.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0507

/-- How 'odnosi se na' in rulebook čl. 44 st. 1 is read. -/
inductive Reading where
  /-- It limits the exemption to the fuel it names (jet fuel). -/
  | limits
  /-- It describes the usual case and says nothing about other aircraft fuel. -/
  | describes
  deriving Repr, DecidableEq

/-- A quantity of fuel the importer imports into Bosnia and Herzegovina. -/
structure Importation where
  /-- A petroleum product of law čl. 5 ('naftni derivati'; aviation petrol is 'motorni benzin', rulebook čl. 3 st. 1 tač. c). -/
  petroleumProduct : Bool
  /-- Fuel for aircraft ('gorivo za avione', law čl. 30 st. 1 tač. f). -/
  aircraftFuel : Bool
  /-- Fuel for jet-engine aircraft ('gorivo za avione na mlazne motore', rulebook čl. 44 st. 1). -/
  jetEngineFuel : Bool
  /-- The aircraft uses it in international traffic ('u međunarodnom saobraćaju'). -/
  internationalTraffic : Bool
  /-- Imported for the importer's own direct use in aviation, or for the owner who uses it directly (čl. 44 st. 1). -/
  directForUser : Bool
  /-- The importer holds the supply document and the owner's statement (rulebook čl. 44 st. 2). -/
  documentsHeld : Bool
  deriving Repr

/-- What happens to the quantity at import. -/
structure Treatment where
  /-- Excise is charged and paid on it. -/
  excisePaid : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 50/09, 80/11, 48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22", article }

/-- Law čl. 30 st. 1 tač. f: "Od plaćanja akciza oslobođeni su sljedeći akcizni proizvodi: … f) gorivo za avione i
brodove u međunarodnom saobraćaju;"

Conditions encoded: an excise product (law čl. 4, 5), fuel for aircraft, used in international traffic. Allowed: no
excise paid. -/
def aircraftFuelExempt : Norm Importation Treatment :=
  { source := lawSrc "čl. 30 st. 1 tač. f"
    scope := fun s => s.petroleumProduct = true ∧ s.aircraftFuel = true ∧ s.internationalTraffic = true
    deontic := .permission fun _ t => t.excisePaid = false }

/-- On `Reading.describes` the paragraph says nothing about fuel that is not jet fuel. -/
def describesOnly (r : Reading) : Exception Importation :=
  { source := rulebookSrc "čl. 44 st. 1 (read as describing the usual case)", holds := fun _ => r = .describes }

/-- Rulebook čl. 44 st. 1 (a contrario): "Oslobađanje od plaćanja akcize iz člana 30. stav (1) tačka f) Zakona, odnosi
se na gorivo za avione na mlazne motore koje porezni obveznik prodaje neposredno krajnjem korisniku (vlasniku) za avio
svrhe u međunarodnom saobraćaju, odnosno uvoznik uvozi za sebe radi neposrednog korištenja u avio svrhe ili za
korisnika (vlasnika) koji to gorivo neposredno koristi u avio svrhe u međunarodnom saobraćaju, …"; st. 2: documents.

Conditions encoded: an excise product, aircraft fuel that is not jet fuel, used in international traffic, imported
directly for the user, documents held. Compliant: excise paid (the exemption does not reach it, so law čl. 4 and 17
tax it). Exception: `Reading.describes`. -/
def onlyJetFuel (r : Reading) : Norm Importation Treatment :=
  { source := rulebookSrc "čl. 44 st. 1 (a contrario)"
    scope := fun s => s.petroleumProduct = true ∧ s.aircraftFuel = true ∧ s.jetEngineFuel = false ∧
      s.internationalTraffic = true ∧ s.directForUser = true ∧ s.documentsHeld = true
    exceptions := [describesOnly r]
    deontic := .duty fun _ t => t.excisePaid = true }

/-- Witness: aviation petrol (tariff 2710 12 31 00) imported for the owner of a piston-engine aircraft, who uses it on a
flight from Mostar to Split, with the invoice and the owner's statement. -/
def witness : Importation :=
  { petroleumProduct := true, aircraftFuel := true, jetEngineFuel := false, internationalTraffic := true,
    directForUser := true, documentsHeld := true }

theorem onlyJetFuel_applies_limits {s : Importation} (h : (onlyJetFuel .limits).scope s) :
    (onlyJetFuel .limits).applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [onlyJetFuel, List.mem_singleton] at he
  subst he
  intro hr
  exact Reading.noConfusion hr

theorem collide : Collide aircraftFuelExempt (onlyJetFuel .limits) witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    onlyJetFuel_applies_limits ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩,
    ⟨⟨false⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: in 2026 an importer registered with the Indirect Taxation Authority imports 2.000 litres of
aviation petrol (Avgas 100LL, tariff 2710 12 31 00) for the owner of a flying club's piston-engine aircraft, who uses
it directly on flights from Mostar to Split and back; the importer holds the invoice and the owner's statement that the
fuel will be used in international traffic. Law čl. 30 st. 1 tač. f: it is fuel for aircraft in international traffic,
so it is exempt and the importer need not pay excise. Rulebook čl. 44 st. 1: the exemption reaches only fuel for
jet-engine aircraft, so the import is taxed as motor petrol (čl. 3 st. 1 tač. c; law čl. 17). The rulebook makes the
importer pay what the law exempts. It is a bylaw of the law and neither yields, so no reconciling rule decides (*lex
superior* names the law). -/
theorem conflict : GenuineConflict aircraftFuelExempt (onlyJetFuel .limits) :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On `Reading.describes` nothing collides: the rulebook says nothing about aircraft fuel that is not jet fuel. -/
theorem no_collision_on_describes (s : Importation) :
    ¬ Collide aircraftFuelExempt (onlyJetFuel .describes) s := by
  intro ⟨_, ⟨_, hall⟩, _⟩
  exact hall (describesOnly .describes) (List.mem_singleton.mpr rfl) rfl

/-- Control: jet fuel is exempt under both; the collision is confined to aircraft fuel that is not jet fuel. -/
theorem no_collision_jet_fuel (r : Reading) (s : Importation) (h : s.jetEngineFuel = true) :
    ¬ Collide aircraftFuelExempt (onlyJetFuel r) s := by
  intro ⟨_, ⟨⟨_, _, hj, _⟩, _⟩, _⟩
  rw [h] at hj
  exact Bool.noConfusion hj

/-- Control: fuel for a flight that is not in international traffic is exempt under neither. -/
theorem no_collision_domestic (r : Reading) (s : Importation) (h : s.internationalTraffic = false) :
    ¬ Collide aircraftFuelExempt (onlyJetFuel r) s := by
  intro ⟨⟨⟨_, _, hi⟩, _⟩, _⟩
  rw [h] at hi
  exact Bool.noConfusion hi

end BihLaw.Findings.Bih0507
