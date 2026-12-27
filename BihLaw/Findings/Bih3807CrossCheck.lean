import BihLaw.Defeasible

/-!
# BIH-3807, second formalization (MH-2566)

Written from the claim and the articles alone (docs/method/cross-check.md), without the first module or the finding's explanation.

Čl. 28 st. 2 of the state law and čl. 6 st. 2 and 3 of the Brčko law fix the entity citizenship of the same child: one who acquires
citizenship of BiH by descent or adoption (st. 1 of each) from parents or adopters with different entity citizenships. The Brčko law is
for residents of the District (čl. 1); the state law is for every child. For a child born abroad whose parents do not agree, the state law
(tač. b, item 2, first dash; descent only) takes the parent who entered the child in the register at a mission of BiH. The Brčko law takes
the parent who first entered the child or first applied, wherever that was.

* **"prvi upisao … ili je prvi podnio zahtjev"**: where one parent applied first and the other had the entry made first, the words fit both
  parents. The norm below accepts either, the reading that collides least, so `witness` needs a father who both applied and had the child
  entered first (at a register office in BiH) and a mother who later had it entered at a mission. Two entries of one birth are irregular
  but occur: FBiH Uputstvo o načinu vođenja matičnih knjiga (51/13, 55/13, 82/13, 6/15) t. 68 has the later ones annulled and the first
  stand. That bylaw is of the Federation, on its own registers, and says nothing on entity citizenship.
* If the words mean whoever took the first step, an application by the father in Brčko before the mother's entry at the mission is enough:
  `conflict_first_step`.
* A single entry, first applied for at the mission, never collides: `no_collision_if_first_at_mission`.

**Priority.** The norms are of two legal orders, so *specialis* and *posterior* do not reach. The Brčko law must agree with the state law
(its čl. 1 st. 3: "Ovaj zakon mora biti u skladu sa Zakonom o državljanstvu Bosne i Hercegovine i zakonima o državljanstvu entiteta"; Statut
čl. 1 st. 4: "Zakoni i odluke svih vlasti Distrikta moraju biti u skladu s važećim zakonima i odlukama institucija Bosne i Hercegovine").
That is an order to whoever makes the District's laws, no clause 'ako nije drugačije određeno': it puts the state norm above
(`outranks`) and does not settle the pair.
-/

namespace BihLaw.Findings.Bih3807CrossCheck

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article }

def brckoLaw (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon Brčko distrikta Bosne i Hercegovine o izboru i promjeni entitetskog državljanstva"
    gazette := "Službeni glasnik Brčko distrikta BiH 32/09"
    article }

/-- The two entities (state law čl. 2 st. 1). -/
inductive Entitet where
  | federacija
  | republikaSrpska
  deriving Repr, DecidableEq

/-- Where the child was born. Brčko District belongs to neither entity alone, so it is a place of its own. -/
inductive MjestoRodjenja where
  | uEntitetu (e : Entitet)
  | uDistriktu
  | uInostranstvu
  deriving Repr, DecidableEq

inductive Roditelj where
  | majka
  | otac
  deriving Repr, DecidableEq

structure Situation where
  /-- The child acquires citizenship of BiH by descent (state law čl. 6). -/
  porijeklom : Bool
  /-- The child, under 18, acquires it by full adoption (čl. 8). -/
  potpunoUsvojeno : Bool
  /-- The family lives in the District: the law is for its residents (čl. 1 st. 1, 2). -/
  prebivalisteUDistriktu : Bool
  /-- Entity citizenship of the mother or female adopter. -/
  majka : Entitet
  /-- Entity citizenship of the father or male adopter. -/
  otac : Entitet
  rodjeno : MjestoRodjenja
  /-- The parents reached an agreement. -/
  dogovorPostignut : Bool
  /-- The parent who first had the child entered in a register. -/
  prviUpisao : Roditelj
  /-- The parent who first applied for an entry. -/
  prviPodnioZahtjev : Roditelj
  /-- The parent who had the child entered in the register of births at a diplomatic or consular mission, if one did. -/
  upisaoUPredstavnistvu : Option Roditelj
  deriving Repr, DecidableEq

def Situation.drzavljanstvo (s : Situation) : Roditelj → Entitet
  | .majka => s.majka
  | .otac => s.otac

/-- State law čl. 28 st. 2 tač. b item 2, first dash: "ako je rođeno u inostranstvu, dijete će: … 2) ako dogovor nije postignut, dijete će
steći: - u slučaju sticanja porijeklom, državljanstvo entiteta roditelja koji je u diplomatsko-konzularnom predstavništvu Bosne i
Hercegovine upisao dijete u matičnu knjigu rođenih". -/
def enteredAtMission : Norm Situation Entitet :=
  { source := stateLaw "čl. 28 st. 2 tač. b"
    scope := fun s => s.porijeklom = true ∧ s.majka ≠ s.otac ∧ s.rodjeno = .uInostranstvu ∧ s.dogovorPostignut = false ∧
      s.upisaoUPredstavnistvu ≠ none
    outranks := fun src => src.jurisdiction = .brcko ∧ src.rank = .law
    deontic := .duty fun s c => ∃ r, s.upisaoUPredstavnistvu = some r ∧ c = s.drzavljanstvo r }

/-- Brčko law čl. 6 st. 3: "Ako roditelji ili usvojitelji ne mogu da postignu dogovor, dijete stiče entitetsko državljanstvo roditelja ili
usvojitelja koji je prvi upisao dijete ili je prvi podnio zahtjev za upis." -/
def firstToEnter : Norm Situation Entitet :=
  { source := brckoLaw "čl. 6 st. 3"
    scope := fun s => s.prebivalisteUDistriktu = true ∧ (s.porijeklom = true ∨ s.potpunoUsvojeno = true) ∧ s.majka ≠ s.otac ∧
      s.dogovorPostignut = false
    deontic := .duty fun s c => c = s.drzavljanstvo s.prviUpisao ∨ c = s.drzavljanstvo s.prviPodnioZahtjev }

/-- Parents from Brčko who do not agree; the child is born abroad. The father (Republika Srpska) applies and has the child entered at the
register office at home; later the mother (Federation) has it entered at the consulate. -/
def witness : Situation :=
  { porijeklom := true, potpunoUsvojeno := false, prebivalisteUDistriktu := true, majka := .federacija, otac := .republikaSrpska
    rodjeno := .uInostranstvu, dogovorPostignut := false, prviUpisao := .otac, prviPodnioZahtjev := .otac
    upisaoUPredstavnistvu := some .majka }

theorem enteredAtMission_witness : enteredAtMission.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl, by decide⟩

theorem firstToEnter_witness : firstToEnter.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, by decide, rfl⟩

theorem clash : Deontic.Clash enteredAtMission.deontic firstToEnter.deontic witness := by
  intro c ⟨⟨r, hr, h1⟩, h2⟩
  have e2 : c = Entitet.republikaSrpska ∨ c = Entitet.republikaSrpska := h2
  have er : some Roditelj.majka = some r := hr
  cases er
  have e1 : c = Entitet.federacija := h1
  subst e1
  cases e2 <;> contradiction

/-- **The conflict.** In `witness` the state law follows the mother, who had the child entered at the mission, and the Brčko law the
father, who was first both to apply and to have it entered. -/
theorem conflict : GenuineConflict enteredAtMission firstToEnter :=
  ⟨witness, ⟨enteredAtMission_witness, firstToEnter_witness, clash⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Čl. 6 st. 3 read as the parent who took the first step, here always the application. -/
def firstStep : Norm Situation Entitet :=
  { firstToEnter with deontic := .duty fun s c => c = s.drzavljanstvo s.prviPodnioZahtjev }

/-- On that reading one entry is enough: the father applied first at home, the only entry was made at the mission for the mother. -/
theorem conflict_first_step : GenuineConflict enteredAtMission firstStep := by
  refine ⟨{ witness with prviUpisao := .majka }, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, by decide, rfl⟩, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨⟨r, hr, h1⟩, h2⟩
  have e2 : c = Entitet.republikaSrpska := h2
  have er : some Roditelj.majka = some r := hr
  cases er
  have e1 : c = Entitet.federacija := h1
  subst e1
  contradiction

/-- The state norm is the one to apply where they collide; that does not cure the District's norm. -/
theorem state_prevails : Prevails enteredAtMission firstToEnter witness := by
  refine ⟨enteredAtMission_witness, firstToEnter_witness, ⟨.superior, Or.inr (Or.inr ⟨rfl, rfl⟩), fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact nomatch (h.1 : Jurisdiction.brcko = .state)
  | posterior => exact nomatch (h.1 : Jurisdiction.brcko = .state)
  | superior =>
    rcases h.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact nomatch (h : Jurisdiction.brcko = .state)
    · exact nomatch (h : Jurisdiction.brcko = .state)
    · exact h
  | express =>
    cases h with
    | inl h => exact h
    | inr h => exact h.1

/-- Control: nothing collides where the parent who had the child entered at the mission was the first to enter it or to apply. -/
theorem no_collision_if_first_at_mission (s : Situation) (r : Roditelj) (h : s.upisaoUPredstavnistvu = some r)
    (hr : s.prviUpisao = r ∨ s.prviPodnioZahtjev = r) : ¬ Collide enteredAtMission firstToEnter s := by
  intro hc
  refine hc.2.2 (s.drzavljanstvo r) ⟨⟨r, h, rfl⟩, ?_⟩
  cases hr with
  | inl h' => exact Or.inl (by rw [h'])
  | inr h' => exact Or.inr (by rw [h'])

/-! ## Added in the comparison with the first module (MH-2566) -/

/-- The same case with the parents exchanged: the mother (Federation) applied and had the child entered first at home, the father (Republika
Srpska) later at the consulate. The laws of the entities do not end the first citizenship here. In `witness` RS law čl. 29 st. 3 might
('U svim slučajevima kad državljanin Republike Srpske stekne državljanstvo Federacije …, prestaje mu državljanstvo Republike Srpske'; see
BIH-3126); FBiH law čl. 27 has a like rule only for a person living in the Republika Srpska who asks for its citizenship. -/
def mirror : Situation := { witness with prviUpisao := .majka, prviPodnioZahtjev := .majka, upisaoUPredstavnistvu := some .otac }

theorem conflict_mirror : GenuineConflictAt enteredAtMission firstToEnter mirror := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, by decide, rfl⟩, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨⟨r, hr, h1⟩, h2⟩
  have e2 : c = Entitet.federacija ∨ c = Entitet.federacija := h2
  have er : some Roditelj.otac = some r := hr
  cases er
  have e1 : c = Entitet.republikaSrpska := h1
  subst e1
  cases e2 <;> contradiction

end BihLaw.Findings.Bih3807CrossCheck
