import BihLaw.Findings.Bih3756
import BihLaw.Findings.Bih3951

/-!
# BIH-3955: no legal remedy when the court refuses the debtor's proposal to enforce on another object instead of real property (RS Zakon o izvršnom postupku čl. 71 st. 9) vs the right to appeal against first-instance acts of courts (Ustav Republike Srpske čl. 113, 16 st. 2)

Formalized in MH-2642.

**The law** ("ZIP"), čl. 71: the debtor may within three days propose another object (st. 1); the court rules on it (st. 3), may accept it if three conditions are likely (st. 4), and refuses it if enforcement would become much longer or harder or the creditor could suffer greater damage (st. 5).
St. 9: 'Против рјешења којим се одбија приједлог извршеника за промјену предмета извршења правни лијек није дозвољен.'

**The Constitution**, čl. 113 st. 1: 'Protiv pojedinačnih akata sudova, upravnih i drugih državnih organa, …, donesenih u prvom stepenu, može se izjaviti žalba nadležnom organu.' St. 2: 'Zakonom se, izuzetno, može isključiti žalba, ako je na drugi način obezbijeđena zaštita prava i zakonitosti.'
Čl. 16 st. 2: 'Svakome je zajamčeno pravo na žalbu ili drugo pravno sredstvo protiv odluke kojom se rješava o njegovom pravu ili na zakonom zasnovanom interesu.'

**Other remedies looked for** (BIH-3942 was rejected because two were found):
* *Later in the same proceedings.* The law on civil procedure, which fills gaps (ZIP čl. 21), lets a ruling be attacked in the appeal against the final decision only where a *separate* appeal is excluded (čl. 233 st. 2: 'посебна жалба није дозвољена'). Čl. 71 st. 9 excludes every 'правни лијек', so this way
  is closed, also in the appeals of čl. 93 st. 3 and 109 st. 5. Extraordinary remedies: excluded (ZIP čl. 14 st. 1).
* *The objection to the enforcement order* (čl. 46, 47). It attacks another act. Its grounds are those 'који спречавају извршење', and a better object prevents nothing; but the list is open ('а нарочито'). Its eight days run from the same service as the three days of the proposal, so they will often
  be over when the refusal comes. Not taken as a remedy (`no_collision_if_objection_counts`).
* *Removal of irregularities* (čl. 45): only acts of the bailiff. *Counter-enforcement* (čl. 54): only after a title or order is set aside, or double payment.
* *An administrative dispute, the request to a court of BIH-3942*: they are against acts of administrative bodies, and this is an act of a court.
* *The RS Constitutional Court*: general acts only (its law, čl. 38 on).
* *The appeal to the Constitutional Court of BiH* (Ustav BiH čl. VI st. 3 b): open 'u pitanjima koja su sadržana u ovom Ustavu', when all effective remedies are used up (its Pravila čl. 18 st. 1). It protects constitutional rights, not the right application of čl. 71 st. 4 and 5, and čl. 113 st. 2 asks for
  protection of rights *and of legality* ('prava i zakonitosti'). The theorem counts it where it is open (`Reading.appellation`), and the conflict stays for a refusal that only misapplies the law.

**Readings.** What counts as protection in another way is `Reading`. Whether čl. 113 st. 1 covers a ruling that only steers the proceedings is the other doubt: this one decides on a proposal the law gives the debtor, under conditions the law sets, by a 'рјешење' and not a 'закључак', the form for
steering (ZIP čl. 11). If it is left out, nothing collides (`no_collision_if_steering_acts_left_out`).

**Priority.** The Constitution is applied (`constitution_prevails`); that names the norm and does not cure the law.
-/

namespace BihLaw.Findings.Bih3955

open BihLaw
open Bih3756 (ustavSource unsettled prevails)
open Bih3951 (zip)

/-- A first-instance ruling on the debtor's proposal. -/
structure Ruling where
  /-- the debtor's proposal of another object is refused -/
  refused : Bool
  /-- the debtor claims the breach of a right under the Constitution of BiH, not only a wrong application of čl. 71 -/
  constitutionalQuestion : Bool
  deriving Repr

/-- Whether the debtor files an appeal that is admissible. -/
abbrev Appeals := Bool

/-- What counts as protection of rights and legality in another way (čl. 113 st. 2). -/
inductive Reading where
  | nothing
  /-- the appeal to the Constitutional Court of BiH, for the questions open to it -/
  | appellation
  /-- also the objection to the enforcement order -/
  | objection
  deriving DecidableEq, Repr

def Reading.secures : Reading → Ruling → Prop
  | .nothing, _ => False
  | .appellation, s => s.constitutionalQuestion = true
  | .objection, _ => True

/-- Čl. 71 st. 9 (quoted above). -/
def noRemedy : Norm Ruling Appeals :=
  { source := zip "čl. 71 st. 9"
    enacted := 20030801
    scope := fun s => s.refused = true
    deontic := .duty fun _ c => c = false }

/-- Čl. 113 st. 1 (quoted above), with st. 2 as its exception: a law excludes the appeal and protection is secured in another way. Every `Ruling` is a first-instance act of a court. -/
def appeal (r : Reading) (extra : List (Exception Ruling)) : Norm Ruling Appeals :=
  { source := ustavSource "čl. 113 st. 1"
    scope := fun _ => True
    exceptions := { source := ustavSource "čl. 113 st. 2", holds := fun s => s.refused = true ∧ r.secures s } :: extra
    deontic := .permission fun _ c => c = true }

def witness : Ruling := ⟨true, false⟩

theorem appeal_applies {r : Reading} (hr : ¬ r.secures witness) : (appeal r []).applies witness := by
  refine ⟨trivial, fun e he => ?_⟩
  cases List.mem_singleton.1 he
  exact fun h => hr h.2

theorem conflict_of {r : Reading} (hr : ¬ r.secures witness) : GenuineConflict noRemedy (appeal r []) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, appeal_applies hr, true, rfl, fun h => Bool.noConfusion h⟩,
    unsettled rfl rfl (fun h => h) (fun h => h)⟩

/-- The witness in words: a creditor has a debtor's flat put up for sale. In time the debtor offers a warehouse that would cover the claim, and makes the conditions of čl. 71 st. 4 likely. The court refuses, wrongly taking it that the sale of a warehouse lasts much longer. The debtor claims only
that čl. 71 was misapplied. Čl. 71 st. 9 allows no remedy; no other protects the law here, the appeal to the Constitutional Court of BiH counted where it is open; so čl. 113 st. 1 allows an appeal. -/
theorem conflict : GenuineConflict noRemedy (appeal .appellation []) :=
  conflict_of fun h => Bool.noConfusion h

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails : Prevails (appeal .appellation []) noRemedy witness :=
  prevails rfl rfl rfl (fun h => h) (fun h => h) (appeal_applies fun h => Bool.noConfusion h) (Norm.applies_of_no_exceptions rfl rfl)

/-! ## Controls -/

/-- If the appeal to the Constitutional Court of BiH does not count at all, the conflict stands too. -/
theorem conflict_if_nothing_counts : GenuineConflict noRemedy (appeal .nothing []) :=
  conflict_of fun h => h

/-- Where a constitutional question is raised, that appeal is protection enough on the theorem's reading. -/
theorem no_collision_if_constitutional_question (s : Ruling) (h : s.constitutionalQuestion = true) : ¬ Collide noRemedy (appeal .appellation []) s :=
  fun hc => hc.2.1.2 _ (List.mem_singleton.2 rfl) ⟨hc.1.1, h⟩

/-- Not taken: the objection to the enforcement order protects the debtor enough. -/
theorem no_collision_if_objection_counts (s : Ruling) : ¬ Collide noRemedy (appeal .objection []) s :=
  fun hc => hc.2.1.2 _ (List.mem_singleton.2 rfl) ⟨hc.1.1, trivial⟩

/-- Not taken: a ruling that only steers the proceedings, as this one would, is no 'pojedinačni akt' of čl. 113. -/
def steering : Exception Ruling :=
  { source := ustavSource "čl. 113 st. 1", holds := fun s => s.refused = true }

theorem no_collision_if_steering_acts_left_out (r : Reading) (s : Ruling) : ¬ Collide noRemedy (appeal r [steering]) s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) hc.1.1

end BihLaw.Findings.Bih3955
