import BihLaw.Defeasible

/-!
# BIH-2153: police entering a university without a court order (FBiH Zakon o krivičnom postupku čl. 78 st. 1) vs no access without the rector's approval (state Okvirni zakon o visokom obrazovanju čl. 23)

Formalized in MH-1591. Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP",
Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20), an unofficial consolidation in `corpus/`. State act: Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini ("OZVO",
Službeni glasnik BiH 59/07, 59/09).

* ZKP čl. 78 st. 1: 'Ovlaštena službena osoba može ući u stan i druge prostorije bez naredbe i bez svjedoka i, po potrebi, izvršiti pretresanje ako stanar
  tog stana to želi, ako neko zove u pomoć, ako je potrebno uhvatiti učinitelja krivičnog djela koji je zatečen na djelu ili radi sigurnosti ljudi i
  imovine, ako se u stanu ili drugoj prostoriji nalazi osoba koja se po naredbi suda ima pritvoriti ili prinudno dovesti ili koja se tu sklonila od
  gonjenja.'
* OZVO čl. 23 st. 1: 'Objekti licenciranih visokoškolskih ustanova su nepovredivi.'
* OZVO čl. 23 st. 2: 'Bez odobrenja rektora univerziteta, direktora visoke škole ili lica koje su oni ovlastili, policija i drugi organi za gonjenje i
  sprečavanje krivičnih djela nemaju pristup univerzitetu ili visokoj školi.'
* OZVO čl. 23 st. 3: 'Izuzetno, s ciljem sprečavanja krivičnog djela ili zaustavljanja izvršenja krivičnog djela mogu se preduzeti neophodne mjere, s tim da
  se o preduzetim radnjama odmah obavijesti uprava univerziteta, odnosno visoke škole.'

**Both govern.** The rooms of a faculty are 'druge prostorije'. The state law addresses 'policija i drugi organi za gonjenje' by name, so it limits the
authorised officers of the ZKP (čl. 21 tač. g) in what they do there; it is no rule of teaching only. The ZKP says nothing on universities.

**The exception of st. 3.** Its aims are to prevent an offence or to stop 'izvršenje', the commission, of one. A person who is hiding after a finished offence,
or whom a court ordered to be detained, threatens no offence and commits none by being there, so seizing that person has neither aim. The exception covers
the grounds of ZKP čl. 78 that concern an offence still to be prevented or under way (`no_collision_in_exception`). The wider reading, that the pursuit which
follows at once still 'stops' the offence, would not reach the witness, where a court order is executed later.

**Priority.** Two legal orders. No clause of either act orders them, and the BiH Constitution's priority clause for itself (čl. III st. 3 tač. b) is not in
play, so `Settled` fails both ways. OZVO čl. 63 st. 1 asks the entity and cantonal laws 'iz oblasti visokog obrazovanja' to be brought into line; the ZKP is none.
-/

namespace BihLaw.Findings.Bih2153

/-- The grounds of ZKP čl. 78 st. 1. -/
inductive Ground where
  /-- the occupant of a dwelling ('stanar tog stana') wishes it: no ground for a university building -/
  | occupantWishes
  | callForHelp
  | catchOffenderInTheAct
  | safetyOfPeopleAndProperty
  /-- a person a court ordered to be detained or brought in is inside -/
  | personUnderCourtOrder
  /-- a person who took refuge from pursuit is inside -/
  | hidingFromPursuit
  deriving DecidableEq, Repr

/-- Police before a building. No court order for the search of the building was issued. -/
structure Entry where
  /-- premises of a licensed university or college -/
  university : Bool
  /-- a ground of ZKP čl. 78 st. 1, if one is given -/
  ground : Option Ground
  /-- approval by the rector, the director or a person they authorised -/
  approved : Bool
  /-- the entry serves to prevent an offence or to stop one under way (OZVO čl. 23 st. 3) -/
  preventsOrStopsOffence : Bool
  deriving Repr

inductive Conduct where
  | enters
  | staysOut
  deriving DecidableEq, Repr

def zkpSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article := "čl. 78 st. 1" }

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

/-- ZKP čl. 78 st. 1 (quoted above). Condition: one of its grounds, the occupant's wish only for a dwelling (added in MH-1927);
any dwelling or other premises. Allowed: entering without an order. -/
def mayEnter : Norm Entry Conduct :=
  { source := zkpSource
    scope := fun s => s.ground ≠ none ∧ (s.ground = some .occupantWishes → s.university = false)
    deontic := .permission fun _ c => c = .enters }

/-- OZVO čl. 23 st. 3 (quoted above). -/
def preventing : Exception Entry :=
  { source := ozvo "čl. 23 st. 3", holds := fun s => s.preventsOrStopsOffence = true }

/-- OZVO čl. 23 st. 2 (quoted above). Conditions: a university or college; no approval. Exception: st. 3. Compliant: the police do not enter. -/
def noAccess : Norm Entry Conduct :=
  { source := ozvo "čl. 23 st. 2"
    scope := fun s => s.university = true ∧ s.approved = false
    exceptions := [preventing]
    deontic := .duty fun _ c => c = .staysOut }

def witness : Entry :=
  { university := true, ground := some .personUnderCourtOrder, approved := false, preventsOrStopsOffence := false }

theorem unsettled : ¬ Settled mayEnter noAccess ∧ ¬ Settled noAccess mayEnter :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- Every entry on a ground of čl. 78 st. 1 other than the wish of a dwelling's occupant, without approval, that neither prevents nor stops an offence. -/
theorem collide_of (s : Entry) (hu : s.university = true) (hg : s.ground ≠ none)
    (ho : s.ground ≠ some .occupantWishes) (ha : s.approved = false)
    (hp : s.preventsOrStopsOffence = false) : Collide mayEnter noAccess s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hg, fun h => absurd h ho⟩,
    ⟨⟨hu, ha⟩, fun e he => by
      cases List.mem_singleton.1 he
      exact fun hx => Bool.false_ne_true (hp.symm.trans hx)⟩,
    .enters, rfl, fun h => Conduct.noConfusion h⟩

/-- The witness in words: a court has ordered the detention of a person for a finished offence. The police learn that the person is in a faculty building; the
rector does not approve their entry, and no new offence threatens. The ZKP lets them go in, the state law gives them no access. -/
theorem conflict : GenuineConflict mayEnter noAccess :=
  ⟨witness, collide_of witness rfl (by decide) (by decide) rfl rfl, unsettled⟩

/-- The police can honour both: they ask for approval and stay out without it. -/
theorem both_can_be_met : ∃ c : Conduct, c = .staysOut := ⟨.staysOut, rfl⟩

/-! ## Controls -/

/-- An offence to be prevented or stopped: OZVO čl. 23 st. 3 lets the police in. -/
theorem no_collision_in_exception (s : Entry) (h : s.preventsOrStopsOffence = true) : ¬ Collide mayEnter noAccess s :=
  not_collide_of_defeated_right ⟨preventing, List.mem_singleton.2 rfl, h⟩

/-- With approval the state law does not bar the entry. -/
theorem no_collision_with_approval (s : Entry) (h : s.approved = true) : ¬ Collide mayEnter noAccess s :=
  fun ⟨_, hb, _⟩ => Bool.false_ne_true (hb.1.2.symm.trans h)

end BihLaw.Findings.Bih2153
