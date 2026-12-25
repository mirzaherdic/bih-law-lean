import BihLaw.Defeasible

/-!
# BIH-1943: release from the citizenship of the Federation: sent to the registry only once final in law (FBiH citizenship rulebook čl. 70 st. 2), entered when the decision is served (FBiH Zakon o državljanstvu čl. 39 st. 4)

Formalized in MH-1402. Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva … (Službene novine Federacije BiH 85/16, in force
29. 10. 2016) and the law it is issued under, Zakon o državljanstvu Federacije BiH (34/16, in force 5. 5. 2016).

* Law čl. 39 st. 4: 'Državljanstvo Federacije koje se stiče naturalizacijom … upisuje se u matičnu knjigu rođenih na osnovu pravomoćnog rješenja …,
  a za prestanak državljanstva Federacije iz člana 16. stav (1) tačka b) ovog zakona upisuje se kada se rješenje o prestanku državljanstva uruči
  (dostavi) stranci prema članu 25. ovog zakona.' Čl. 16 tač. b is release ('otpustom'); by čl. 25 st. 1 the citizenship ends on the day of service.
* Rulebook čl. 70 st. 2: 'Kada rješenje o prestanku državljanstva Federacije iz člana 69. ovog pravilnika postane pravosnažno, Federalno
  ministarstvo po službenoj dužnosti primjerak tog rješenja dostavlja matičnoj službi općine i grada radi upisa prestanak državljanstva …'. Čl. 69
  covers release and the end by international agreement.

**When the decision becomes final.** It is one 'protiv koga se ne može izjaviti žalba niti pokrenuti upravni spor' (Zakon o upravnom postupku
čl. 13). No appeal lies, but an administrative dispute does (law čl. 38 st. 2, rulebook čl. 69 st. 3), within '30 dana od dana dostavljanja upravnog
akta stranci' (Zakon o upravnim sporovima čl. 18 st. 2). So it is final more than 30 days after service, later if the party sues.

**How long the entry may take.** Čl. 39 st. 4 names no number of days. The proof grants all the time the registers law gives: 15 days
to send an act to the registrar (Zakon o matičnim knjigama čl. 48) and 8 days to enter it (čl. 40 st. 1), 23 in all, counted from service.
The registrar enters only what the decision before them contains (čl. 39 st. 1), so the entry does not precede the sending.

**What this rests on.** (1) 'Upisuje se kada se … uruči' sets the time of the entry. The contrast in the same sentence with acquisition ('na osnovu
pravomoćnog rješenja') and the reference to čl. 25 speak for it. Read as naming only the ground of the entry, nothing collides
(`apart_if_only_ground`). (2) The rulebook sets the moment of sending. Read as adding a copy with the clause of finality to an earlier one, nothing
collides (`apart_if_second_copy`); neither the paragraph nor čl. 47 tač. b speaks of an earlier one.

**The registers law** (čl. 48) also counts its 15 days from finality. That is an outer limit, which does not forbid sending earlier; it is general
and earlier than čl. 39 st. 4, so it does not displace it.

**Priority.** A bylaw against the law it executes: no reconciling rule reaches the pair; the law is to be applied (`law_prevails`).

Days are calendar days on one line.
-/

namespace BihLaw.Findings.Bih1943

open BihLaw

/-- The ground on which the citizenship ends by a decision of the Federal Ministry. -/
inductive Ground where
  /-- law čl. 16 tač. b -/
  | release
  /-- law čl. 16 tač. d -/
  | agreement
  deriving DecidableEq, Repr

/-- A decision of the Federal Ministry ending a person's citizenship. -/
structure Decision where
  ground : Ground
  /-- the day it is served on the party -/
  served : Nat
  /-- the day it becomes final in law -/
  final : Nat
  /-- the 30 days for an administrative dispute have run (ZUS čl. 18 st. 2, ZUP čl. 13) -/
  disputeTime : served + 30 < final

/-- What the Ministry and the registry do. -/
structure Handling where
  /-- the day the decision is first sent to the registry -/
  sent : Nat
  /-- the day a copy with the clause of finality is sent -/
  finalCopySent : Nat
  /-- the day the end of the citizenship is entered -/
  entered : Nat
  deriving Repr

/-- Registers law čl. 48 (15 days to send) and čl. 40 st. 1 (8 days to enter), granted from service. -/
def registryDays : Nat := 15 + 8

/-- Rulebook čl. 70 st. 2 (quoted above). Condition encoded: a decision ending the citizenship, on either ground (every situation). Compliant:
it is sent once final, not before. -/
def sentWhenFinal : Norm Decision Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana",
        gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25", article := "čl. 70 st. 2" }
    enacted := 20161029
    scope := fun _ => True
    deontic := .duty fun d h => d.final ≤ h.sent }

/-- Law čl. 39 st. 4 (quoted above). Condition encoded: the citizenship ends by release. Compliant: the end is entered from the decision sent, on
service, within the registers law's days. -/
def enteredWhenServed : Norm Decision Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 34/16", article := "čl. 39 st. 4" }
    enacted := 20160505
    scope := fun d => d.ground = .release
    deontic := .duty fun d h => h.sent ≤ h.entered ∧ d.served ≤ h.entered ∧ h.entered ≤ d.served + registryDays }

/-- In every release, whenever it was served and whether or not the party sues, the two cannot both be met. -/
theorem collide {d : Decision} (h : d.ground = .release) : Collide sentWhenFinal enteredWhenServed d := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro c ⟨hs, he, _, hl⟩
  have hs' : d.final ≤ c.sent := hs
  have hl' : c.entered ≤ d.served + (15 + 8) := hl
  have := d.disputeTime
  omega

/-- A release served on 1 March (day 60 of the year), not disputed: final on day 91. -/
def witness : Decision := { ground := .release, served := 60, final := 91, disputeTime := by decide }

/-- The witness in words: the decision releasing a man from citizenship is served on 1 March and he does not sue. His citizenship ends that day and
the law has the end entered then, at the latest within the 23 days the registers law gives for sending and entering. The rulebook has the Ministry
send the decision only when it is final, on 1 April. -/
theorem conflict : GenuineConflict sentWhenFinal enteredWhenServed :=
  ⟨witness, collide rfl, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails : Prevails enteredWhenServed sentWhenFinal witness :=
  have h := collide (d := witness) rfl
  (superior_beats_posterior (a := enteredWhenServed) (b := sentWhenFinal) rfl (by unfold Rank.Above; decide)
    (fun h => h) (fun h => h) h.2.1 h.1).2

/-- Law čl. 39 st. 4 under a reading **not** taken: service is only the ground of the entry, made at any time after it. -/
def groundOnly : Norm Decision Handling :=
  { enteredWhenServed with deontic := .duty fun d h => h.sent ≤ h.entered ∧ d.served ≤ h.entered }

theorem apart_if_only_ground (d : Decision) : ¬ Collide sentWhenFinal groundOnly d := by
  intro ⟨_, _, h⟩
  have := d.disputeTime
  exact h ⟨d.final, d.final, d.final⟩ ⟨Nat.le_refl _, Nat.le_refl _, show d.served ≤ d.final by omega⟩

/-- Rulebook čl. 70 st. 2 under a reading **not** taken: a copy goes out on finality, whatever was sent before. -/
def secondCopy : Norm Decision Handling :=
  { sentWhenFinal with deontic := .duty fun d h => d.final ≤ h.finalCopySent }

theorem apart_if_second_copy (d : Decision) : ¬ Collide secondCopy enteredWhenServed d :=
  fun ⟨_, _, h⟩ =>
    h ⟨d.served, d.final, d.served⟩ ⟨Nat.le_refl _, Nat.le_refl _, Nat.le_refl _, Nat.le_add_right _ _⟩

/-- Control: for the end by international agreement čl. 39 st. 4 sets no time. -/
theorem apart_for_agreement (d : Decision) (h : d.ground = .agreement) : ¬ Collide sentWhenFinal enteredWhenServed d :=
  fun ⟨_, hb, _⟩ => Ground.noConfusion (h.symm.trans hb.1)

end BihLaw.Findings.Bih1943
