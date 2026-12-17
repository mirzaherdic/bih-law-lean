import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0429: the Parliament of the Federation to adopt the basic package of health rights "najkasnije u roku od 90 dana od dana stupanja na snagu ovog zakona", a period that ended four years before the duty was written

Federacija BiH, Zakon o zdravstvenom osiguranju (Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18,
61/22; amendments applied in `corpus/`, no official consolidated text), čl. 35 st. 2, replaced by 7/02 čl. 7: the
Parliament of the Federation, on the Government's proposal, is to fix the scope of the rights of compulsory health
insurance (the basic package of health rights) "najkasnije u roku od 90 dana od dana stupanja na snagu ovog zakona".

**The period is 7/02's.** The 1997 wording of st. 2 set no period: "Obim prava obaveznog zdravstvenog osiguranja iz
člana 32. ovog zakona, za svaku kalendarsku godinu utvrdit će Parlament Federacije." (30/97, the base text as
`scripts/corpus/fbih_health_insurance.py --base-only` prints it). The only period in the article is the one 7/02
wrote.

**The reading.** Inside the act, "ovaj zakon" is the Zakon o zdravstvenom osiguranju of 1997, whose entry into force
čl. 129 fixes: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u "Službenim novinama Federacije BiH"."
(30/97, the issue of 25 December 1997, `meta.json` `published`; in force 2 January 1998). The same sentence says
"iz člana 32. ovog zakona", which can only be the act's čl. 32 (7/02 has 24 articles). Read so (`Reading.act`), the
90 days ended on 2 April 1998, more than three years before the House of Peoples voted 7/02 (21 December 2001; the
House of Representatives on 31 January 2002; the President's promulgation decree, Broj 01-3-8/02 of 12 February
2002, in the Federal Ministry of Health's copy of 7/02) and before it entered into force (21 February 2002, the day
after the issue of 20 February 2002, its čl. 24 "narednog dana od dana objavljivanja"; the issue's date from the
gazette's act list). 7/02's own transitional and final articles (čl. 20 to 24: decisions and rulebooks within 30
days, statutes within 60, re-registration of the institutes, the start of the solidarity fund, entry into force)
say nothing on the period of čl. 35 st. 2 (read in the Government's register text of 7/02). The other reading
(`Reading.amendingLaw`) counts from 7/02's entry into force; the duty is then meetable (`amendingLaw_meetable`).
The finding rests on the first reading, as BIH-0409, BIH-0410 and BIH-0421 to BIH-0428 do.

**A duty of the legislature.** The addressee is the Parliament that makes the law. `docs/method.md` defines an
impossible duty by the duty's scope and compliance condition, whoever the addressee; the article states a duty in the
words the act uses for duties ("će utvrditi … najkasnije u roku od 90 dana", the form 7/02 čl. 20 uses for the
Government's duties), and nothing makes it a mere power. That the Parliament may change the law, and that no
sanction attaches, does not make the time limit something the text does not say; it bears on severity (low), not on
the defect.
-/

namespace BihLaw.Findings.Bih0429

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 30/97: the issue of 25 December 1997 (`meta.json` `published`), in force on the eighth day after publication
(čl. 129). -/
def published30 : Date := ⟨1997, 12, 25⟩
def inForce30 : Date := published30.addDays 8
theorem inForce30_eq : inForce30 = ⟨1998, 1, 2⟩ := by decide +kernel

/-- 7/02: voted by the House of Peoples on 21 December 2001 and by the House of Representatives on 31 January 2002
(the promulgation decree), the issue of 20 February 2002 (the gazette's act list), in force the next day (its
čl. 24). -/
def votedFirst7 : Date := ⟨2001, 12, 21⟩
def published7 : Date := ⟨2002, 2, 20⟩
def inForce7 : Date := published7.addDays 1
theorem inForce7_eq : inForce7 = ⟨2002, 2, 21⟩ := by decide +kernel

/-- The last day of the 90 days "od dana stupanja na snagu ovog zakona", on each reading. -/
def deadline : Reading → Date
  | .act => inForce30.addDays 90
  | .amendingLaw => inForce7.addDays 90

theorem deadline_act : deadline .act = ⟨1998, 4, 2⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2002, 5, 22⟩ := by decide +kernel

/-- The Parliament of the Federation on a day. -/
structure Situation where
  /-- čl. 35 st. 2: "Parlament Federacije" -/
  parliament : Bool
  /-- a basic package of health rights under st. 2 has already been adopted (then nothing is left to do) -/
  packageAdopted : Bool
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22",
    article }

/-- čl. 35 st. 2: "Obim prava obaveznog zdravstvenog osiguranja iz člana 32. ovog zakona, kao i drugih prava iz
obaveznog zdravstvenog osiguranja (u daljem tekstu: osnovni paket zdravstvenih prava), će utvrditi Parlament
Federacije, na prijedlog Vlade Federacije, najkasnije u roku od 90 dana od dana stupanja na snagu ovog zakona,
uključujući pri tom i: …"

Conditions encoded: the addressee is the Parliament of the Federation, on a day the paragraph in its 7/02 wording
governs (from 7/02's entry into force, 21 February 2002; before, st. 2 set no period). No exception is written
elsewhere: st. 3 ("Do donošenja osnovnog paketa zdravstvenih prava, Vlada Federacije će privremeno utvrditi …")
provides for the time until the package is adopted and takes no case out of st. 2.

Complying (conduct: the day the package is adopted): a Parliament that has already adopted a package needs nothing
(counting it as complying only helps compliance); otherwise the package is adopted on a calendar day no later than
the last day of the 90 days, and not before the first House voted the provision that calls for it (21 December 2001):
a package "u daljem tekstu: osnovni paket zdravstvenih prava", with the federal priority programmes 7/02 created,
cannot be adopted under a provision no House has yet voted. Any later bound (the second House's vote, entry into
force) and the Government's proposal ("na prijedlog Vlade Federacije", left out) only make compliance harder. -/
def adoptAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 35 st. 2",
    enacted := 20020221,
    scope := fun s => s.parliament = true ∧ inForce7 ≤ s.day,
    deontic := .duty fun s d => s.packageAdopted = true ∨ (d.Valid ∧ d ≤ deadline r ∧ votedFirst7 ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def adopt : Norm Situation Date := adoptAt .act

/-- The witness: the Parliament of the Federation on 21 February 2002, the day 7/02 enters into force, with no basic
package adopted (the Parliament adopted one only in 2008–2009, Službene novine Federacije BiH 21/09, its preamble:
the House of Representatives on 18 November 2008, the House of Peoples on 19 March 2009). The paragraph governs it; complying would need the package adopted by 2 April 1998 and not
before 21 December 2001, and no day is both. -/
def witness : Situation := { parliament := true, packageAdopted := false, day := ⟨2002, 2, 21⟩ }

theorem defect : ImpossibleDuty adopt := by
  refine (impossibleDuty_iff (n := adopt) rfl).2 ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [adopt, adoptAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := votedFirst7) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 7/02's entry into force (to 22 May 2002), the duty can be met in every situation it
governs (the package adopted on 15 April 2002, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2002, 4, 15⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0429
