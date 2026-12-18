import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0534: the Council of Ministers' decision on the abolished Uprava due "u roku od 60 dana od dana stupanja na snagu ovog zakona", a period that ended before the article was written

Zakon o ministarstvima i drugim organima uprave Bosne i Hercegovine (Službeni glasnik BiH 5/03, 42/03, 26/04, 42/04,
45/06, 88/07, 35/09, 59/09, 103/09, 87/12, 6/13, 19/16, 83/17; the unofficial consolidated text of January 2019 in
`corpus/`, so findings cite the gazette numbers), čl. 29a: "Stupanjem na snagu ovog zakona, Arhiv Bosne i
Hercegovine će, … preuzeti Arhiv i dokumentaciju Uprave za geodetske i imovinskopravne poslove, a odluku o statusu
opreme, inventara, sredstava za rad, službenih prostorija i zaposlenih u upravi, donijet će Vijeće ministara, na
prijedlog Ministarstva civilnih poslova, u roku od 60 dana od dana stupanja na snagu ovog zakona."

The article was inserted by the Zakon o izmjenama i dopunama Zakona o ministarstvima i drugim organima uprave BiH,
Službeni glasnik BiH 103/09 (read in the Ministry of Justice of BiH's library copy through the Wayback Machine,
mpr.gov.ba/biblioteka/zakoni/bs/'Izm i dop Zak o min BJ 103_09.pdf', the Serbian edition, as `meta.json` says of that
library's 103/09): čl. 13 "Iza člana 29. dodaje se novi član 29a. koji glasi: …"; its preamble: adopted at the
sittings of the House of Representatives and of the House of Peoples "održanoj 30. decembra 2009. godine"; its čl. 16
"Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u "Službenom glasniku BiH"."; issue 103/09 is dated 30
December 2009 in the act list of Službeni glasnik BiH (sluzbenilist.ba, `gazette_toc.py --gazette bih --from 2009`).
103/09 states no period of its own for the decision.

**The reading.** Inside the act, "ovaj zakon" is the Zakon o ministarstvima i drugim organima uprave Bosne i
Hercegovine, whose entry into force čl. 32 fixes: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u
"Službenom glasniku BiH"." (5/03 published 7 March 2003, `meta.json` `published`; in force 15 March 2003). Read so
(`Reading.act`), the 60 days ended on 14 May 2003, six and a half years before 103/09 was adopted. Counted from
103/09's entry into force (7 January 2010, `Reading.amendingLaw`) the duty is meetable. The finding rests on the first
reading. The Archive's takeover "Stupanjem na snagu ovog zakona" in the same sentence was, on that reading, due on 15
March 2003 too; it is not formalized here.
-/

namespace BihLaw.Findings.Bih0534

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 5/03: published 7 March 2003 (the issue page, `meta.json` `published`), in force on the eighth day (čl. 32). -/
def published5 : Date := ⟨2003, 3, 7⟩
def inForce5 : Date := published5.addDays 8
theorem inForce5_eq : inForce5 = ⟨2003, 3, 15⟩ := by decide +kernel

/-- 103/09: adopted by both Houses on 30 December 2009 (its preamble), published on 30 December 2009 (act list of the
gazette), in force on the eighth day after publication (its čl. 16). -/
def adopted103 : Date := ⟨2009, 12, 30⟩
def published103 : Date := ⟨2009, 12, 30⟩
def inForce103 : Date := published103.addDays 8
theorem inForce103_eq : inForce103 = ⟨2010, 1, 7⟩ := by decide +kernel

def start : Reading → Date
  | .act => inForce5
  | .amendingLaw => inForce103

def deadline (r : Reading) : Date := (start r).addDays 60

theorem deadline_act : deadline .act = ⟨2003, 5, 14⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2010, 3, 8⟩ := by decide +kernel

/-- The Council of Ministers on a day. -/
structure Situation where
  /-- the addressee is the Council of Ministers of BiH -/
  council : Bool
  /-- the day of the situation -/
  day : Date
  /-- it has taken the decision on the status of the equipment, inventory, means of work, premises and staff of the
  Uprava za geodetske i imovinskopravne poslove -/
  hasDecision : Bool

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o ministarstvima i drugim organima uprave Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 5/03, 42/03, 26/04, 42/04, 45/06, 88/07, 35/09, 59/09, 103/09, 87/12, 6/13, 19/16, 83/17",
    article }

/-- čl. 29a, its second clause (quoted above; "donijet će", the future of the act's transitional provisions stating a
duty).

Conditions encoded: the addressee is the Council of Ministers, on a day the article governs (from 103/09's entry into
force, 7 January 2010; the article did not exist before). The proposal of the Ministry of Civil Affairs is a step of
the procedure, not a condition of the duty: leaving it out only helps compliance. No exception is written elsewhere.

Complying (conduct: the day the Council takes the decision): a Council that already has it needs nothing; otherwise
the decision is taken on a calendar day no later than the last day of the 60 days, and not before the article was
adopted (30 December 2009): a decision cannot be taken under an article that is not yet a law's. Any later bound only
makes compliance harder. -/
def decideAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 29a",
    enacted := 20100107,
    scope := fun s => s.council = true ∧ inForce103 ≤ s.day,
    deontic := .duty fun s d =>
      s.hasDecision = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted103 ≤ d) }

/-- The article on the reading the finding rests on. -/
def decision : Norm Situation Date := decideAt .act

/-- The witness: the Council of Ministers on 7 January 2010, the day čl. 29a enters into force, without the decision.
The article governs it; complying would need the decision by 14 May 2003 and not before 30 December 2009. -/
def witness : Situation := { council := true, day := ⟨2010, 1, 7⟩, hasDecision := false }

theorem defect : ImpossibleDuty decision := by
  refine (impossibleDuty_iff (n := decision) rfl).2
    ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [decision, decideAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted103) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 103/09's entry into force (to 8 March 2010), the duty can be met in every situation it
governs (a decision taken on 1 February 2010, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (decideAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := decideAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2010, 2, 1⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0534
