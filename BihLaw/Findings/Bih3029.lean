import BihLaw.Defeasible

/-!
# BIH-3029: personal data for an authority that has only a legitimate interest in them: the Agency may transfer them (state Pravilnik o načinu pristupa evidencijama čl. 9 st. 1) vs the rules of transfer in the law (state Zakon o Agenciji za identifikacione dokumente čl. 9 st. 3)

Formalized in MH-2862.

* Rulebook (Službeni glasnik BiH 35/09, 55/15) čl. 9 st. 1: 'Agencija je ovlaštena izvršiti prijenos ličnih podataka prijemnom organu, na osnovu pisanog zahtjeva ako je to potrebno radi obavljanja
  poslova u okviru zakonom utvrđene nadležnosti istog ili ostvarivanje njegovih zakonitih interesa.'
* Law (56/08) čl. 9 st. 3: 'Prijenos podataka vrši se prema zahtjevu u skladu sa sljedećim pravilima: a) ukoliko zahtjev podnosi izvorni organ odgovarajućih podataka …; b) ukoliko zahtjev podnosi
  prijemni organ koji je izričito zakonski ovlašten da pristupa takvim podacima ili ih prenosi; c) ukoliko zahtjev podnosi prijemni organ koji nije u mogućnosti izvršavati svoje zakonske obaveze bez
  pristupa traženim podacima; …'

**Is the list closed?** Read as closed. The transfer 'vrši se … u skladu sa sljedećim pravilima', and each of tač. a to c names, with 'ukoliko', who may ask and when. If a wider ground were enough,
tač. b and c would rule on nothing; tač. e has the requests under c state the legal duties, and no point says what a request on another ground states. Čl. 2 tač. d calls a receiving authority one that
has access 'u skladu s relevantnim zakonima BiH'. BIH-1885 rests on the same reading. The word 'samo' is missing, so this is an inference: `no_collision_if_open_list`.

**Other readings not taken.** Čl. 9 st. 1 of the law read without st. 3 (`no_collision_if_free_exchange`). Rulebook čl. 9 st. 2, which asks for proof of the 'pravni osnov za korištenje podataka', as a
reference back to the grounds of the law (`no_collision_if_legal_basis_means_law`): it would leave the words on legitimate interests without effect, and names no ground of the law.

**Which data.** Registers opened by a special law fall under tač. b: residence (residence law čl. 14b, with its own rule), and vehicles and drivers, whose records 'državni organi' may use
(road traffic law čl. 244 st. 3). The witness asks for data of the identity card register, which no law read opens to it.

**Priority.** A bylaw against the law it carries out: *lex superior* names the law and does not settle.
-/

namespace BihLaw.Findings.Bih3029

open BihLaw

/-- A written request of an authority for personal data from the Agency's registers. -/
structure Request where
  written : Bool
  /-- the authority is the source of the data and its own laws on them allow it (tač. a) -/
  sourceAuthority : Bool
  /-- a law expressly authorises it to have or transfer such data (tač. b) -/
  expresslyAuthorised : Bool
  /-- it cannot carry out its legal duties without the data (tač. c) -/
  cannotDoWithout : Bool
  /-- the data are needed for tasks within its competence under a law -/
  neededForTasks : Bool
  /-- the data are needed to realise its legitimate interests -/
  neededForInterests : Bool
  deriving Repr

/-- The Agency's conduct. -/
structure Conduct where
  transfers : Bool
  deriving DecidableEq, Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 56/08", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o načinu pristupa evidencijama i razmjeni podataka",
    gazette := "Službeni glasnik BiH 35/09, 55/15", article }

/-- One of the grounds of the law, čl. 9 st. 3 tač. a to c. -/
def LawGround (r : Request) : Prop :=
  r.sourceAuthority = true ∨ r.expresslyAuthorised = true ∨ r.cannotDoWithout = true

/-- Rulebook čl. 9 st. 1 (quoted above). Conditions: a receiving authority (not the source), a written request, need for its tasks or its legitimate interests. Allowed: the transfer. -/
def mayTransfer : Norm Request Conduct :=
  { source := rulebookSource "čl. 9 st. 1"
    scope := fun r => r.written = true ∧ r.sourceAuthority = false ∧ (r.neededForTasks = true ∨ r.neededForInterests = true)
    deontic := .permission fun _ c => c.transfers = true }

/-- Law čl. 9 st. 3 (quoted above), read as a closed list. Condition: a request for a transfer. Compliant: a transfer only on a ground of tač. a to c. `more`: further exceptions, for the readings
not taken. -/
def onlyOnGrounds (more : List (Exception Request)) : Norm Request Conduct :=
  { source := lawSource "čl. 9 st. 3"
    enacted := 20080722
    scope := fun _ => True
    exceptions := more
    deontic := .duty fun r c => c.transfers = true → LawGround r }

/-- An authority wants the identity card data of persons it is in a civil dispute with. -/
def witness : Request :=
  { written := true, sourceAuthority := false, expresslyAuthorised := false, cannotDoWithout := false, neededForTasks := false, neededForInterests := true }

theorem no_ground : ¬ LawGround witness := by
  intro h
  rcases h with h | h | h <;> cases h

/-- The witness in words: an authority in a civil dispute of its own asks the Agency in writing for data of the other side from the identity card register. It has a legitimate interest; no law authorises
it to have them, and it can do its legal duties without them. The rulebook lets the Agency transfer them, the law does not. -/
theorem conflict : GenuineConflict mayTransfer (onlyOnGrounds []) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl⟩, Norm.applies_of_no_exceptions rfl trivial, ⟨true⟩, rfl, fun h => no_ground (h rfl)⟩,
    unsettled_of_rank_ne (by simp [mayTransfer, onlyOnGrounds, lawSource, rulebookSource]) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- On a ground of the law nothing collides. -/
theorem no_collision_on_ground (more : List (Exception Request)) (r : Request) (h : LawGround r) : ¬ Collide mayTransfer (onlyOnGrounds more) r :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- If the list were only of examples, a legitimate interest could be a further ground. -/
def openList : Exception Request := { source := lawSource "čl. 9 st. 3", holds := fun r => r.neededForTasks = true ∨ r.neededForInterests = true }

theorem no_collision_if_open_list (r : Request) : ¬ Collide mayTransfer (onlyOnGrounds [openList]) r :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self ..) hc.1.1.2.2

/-- If čl. 9 st. 1 of the law opened every register to every authority. -/
def freeExchange : Exception Request := { source := lawSource "čl. 9 st. 1", holds := fun _ => True }

theorem no_collision_if_free_exchange (r : Request) : ¬ Collide mayTransfer (onlyOnGrounds [freeExchange]) r :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self ..) trivial

/-- The rulebook's permission if the legal basis of its čl. 9 st. 2 had to be a ground of the law. -/
def mayTransferOnLawGround : Norm Request Conduct :=
  { mayTransfer with exceptions := [{ source := rulebookSource "čl. 9 st. 2", holds := fun r => ¬ LawGround r }] }

theorem no_collision_if_legal_basis_means_law (r : Request) : ¬ Collide mayTransferOnLawGround (onlyOnGrounds []) r :=
  fun ⟨h1, _, _, _, hn⟩ => h1.2 _ (List.mem_cons_self ..) fun h => hn fun _ => h

end BihLaw.Findings.Bih3029
