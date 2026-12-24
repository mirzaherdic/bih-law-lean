import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1774: ban on the work of a preschool institution 'do otklanjanja nedostataka' (Kanton 10, Zakon o predškolskom odgoju i obrazovanju čl. 72 st. 3) vs a ban on a legal person's activity of at most six months (FBiH Zakon o prekršajima čl. 32 st. 4)

Formalized in MH-1285. This module also holds what its twin BIH-1775 (Posavina) shares: the situation type, the federal limit, the shape
of the cantonal ban and the general theorems.

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 changed čl. 18, 56,
75 and 97 only).
* čl. 12 st. 2: 'Organi ovlašteni za donošenje propisa o prekršajima mogu propisivati samo kazne i zaštitne mjere predviđene ovim zakonom i u
  granicama koje određuje ovaj zakon.'
* čl. 28 st. 2 tač. 2: 'zabrana vršenja poziva, djelatnosti ili dužnosti' is one of the listed protective measures.
* čl. 29 st. 1: 'Kada razlozi za izricanje zaštitnih mjera prestanu postojati, zaštitna mjera bit će opozvana.'
* čl. 32 st. 4: 'Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti ili narediti zatvaranje poslovnih prostorija ili
  nametnuti druga ograničenja u vršenju djelatnosti pravnom licu u periodu do šest mjeseci koja se ukažu odgovarajućim u sprečavanju budućeg
  činjenja prekršaja.'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The cantonal law.** Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji, Narodne novine Hercegbosanske županije 8/09
(23. 10. 2009), in force 31. 10. 2009.
* čl. 72 st. 1: 'Ako predškolska ustanova započne s obavljanjem djelatnosti predškolskog odgoja prije nego što dobije odobrenje za početak rada,
  ili ukoliko nastavi s radom nakon što se utvrdi da je prestala ispunjavati uvjete potrebne za rad, kaznit će se za prekršaj …'
* čl. 72 st. 3: 'Za prekršaj propisan ovim člankom uz novčanu kaznu može se izreći i određena zaštitna mjera zabrane rada predškolskoj ustanovi
  do otklanjanja nedostataka.'
* čl. 2 st. 3: 'Predškolske ustanove su javne ustanove …'; čl. 15 st. 1 and 19 have them entered in the court register of institutions. An
  institution 'ima svojstvo pravnog lica' (Uredba sa zakonskom snagom o ustanovama, Službeni list Republike Bosne i Hercegovine 6/92, 8/93,
  13/94, čl. 1 st. 2) and gets it by that entry (čl. 46 st. 3).

**The collision.** The cantonal ban has its own end, the removal of the defects, and no longest duration; the federal one ends after six months
at the latest. Where the defects last longer, the ban the canton allows still runs when the ZP no longer allows it. Where they are removed
within six months nothing collides (`no_collision_if_remedied_in_time`), and čl. 29 st. 1 of the ZP ends the ban then too.

**Readings not taken.**
* The federal limit read into the cantonal words: until the defects are removed, at the latest after six months. Then nothing collides
  (`no_conflict_if_capped`). The canton's text names one end only, and a ban that lapses while the defects remain is not one 'do otklanjanja
  nedostataka'; that the ZP is applied instead (čl. 113 st. 2) is what the collision comes to, not what the canton says.
* The ban as an additional kind of measure (ZP čl. 28 st. 3): a ban on the work of an institution is the listed ban on an activity (čl. 28 st. 2
  tač. 2) or the closing of premises (čl. 32 st. 4). The end it is given makes no new kind (the same question in BIH-1765).
* 'U periodu do šest mjeseci' for the 'druga ograničenja' only: that would leave a total ban without a longest duration, against čl. 12 st. 2
  and čl. 30 ('najvišu zakonsku granicu trajanja te vrste zaštitne mjere').
On the last two the limit does not reach the ban and nothing collides (`no_conflict_if_limit_does_not_reach`).

**Not this measure.** The inspector's and the Ministry's own bans (čl. 16, 69 st. 2) are administrative acts, not sanctions for a misdemeanour; the ZP
does not limit them, so the practical difference may be small.

Modelling choices. Conduct: the court's decision on the ban. The months a ban runs depend on when the defects are removed, a fact of the
situation. The cantonal norm is a permission ('može se izreći'), the federal one a duty on what may be imposed.

**Priority.** Two legal orders: neither the later nor the special law prevails, and no cantonal clause yields. ZP čl. 113 st. 2 is written as
`overrides`, which has effect only within one order; `docs/method/conflicts.md` ("Čl. 113 of the FBiH misdemeanour law") keeps a cantonal law
outside the limits as a finding.
-/

namespace BihLaw.Findings.Bih1774

open BihLaw

/-- The two offences of st. 1 of the penal article, and any other. -/
inductive Offence where
  /-- Began work before the approval. -/
  | beforeApproval
  /-- Went on working after it was found that it no longer meets the conditions. -/
  | conditionsLost
  | other
  deriving Repr, DecidableEq

/-- An accused whom the misdemeanour court finds responsible. -/
structure Case where
  /-- 'okrivljeno pravno lice' (ZP čl. 32 st. 4). -/
  legalPerson : Bool
  /-- 'predškolska ustanova', not the responsible person in it. -/
  preschool : Bool
  offence : Offence
  /-- A fine is imposed too ('uz novčanu kaznu'). -/
  fined : Bool
  /-- Months from the start of the ban until the defects are removed. -/
  monthsToRemedy : Nat
  deriving Repr

/-- What the court does about the institution's work. -/
inductive Decision where
  | noBan
  /-- A ban 'do otklanjanja nedostataka', with no other end. -/
  | untilRemedied
  /-- A ban until the defects are removed, at the latest after `months`. -/
  | untilRemediedAtMost (months : Nat)
  deriving Repr, DecidableEq

/-- How many months the ban runs. -/
def runs (c : Case) : Decision → Nat
  | .noBan => 0
  | .untilRemedied => c.monthsToRemedy
  | .untilRemediedAtMost m => min c.monthsToRemedy m

/-! ## The federal limit -/

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 32 st. 4" }

/-- ZP čl. 32 st. 4 with čl. 12 st. 2 (quoted above). Condition: the accused is a legal person. Compliant: no ban, or one that runs at most six
months. It overrides contrary laws in the Federation (čl. 113 st. 2). -/
def limit : Norm Case Decision :=
  { source := federalSource
    enacted := 20140814
    scope := fun c => c.legalPerson = true
    overrides := fun src => src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧
      src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun c d => runs c d ≤ 6 }

/-! ## The shape of the cantonal ban -/

/-- 'Za prekršaj propisan ovim člankom uz novčanu kaznu može se izreći i određena zaštitna mjera zabrane rada predškolskoj ustanovi do otklanjanja
nedostataka.' Conditions: a preschool institution, one of the two offences of st. 1, a fine. Allowed: no ban, or a ban until the defects are
removed. -/
def openBan (src : Source) (inForce : Nat) : Norm Case Decision :=
  { source := src
    enacted := inForce
    scope := fun c => c.preschool = true ∧ c.offence ≠ .other ∧ c.fined = true
    deontic := .permission fun _ d => d = .noBan ∨ d = .untilRemedied }

/-- An institution that went on working without the required rooms and still lacks them after seven months. -/
def witness : Case :=
  { legalPerson := true, preschool := true, offence := .conditionsLost, fined := true, monthsToRemedy := 7 }

/-- Such a cantonal ban is in genuine conflict with the federal limit. -/
theorem genuine_of_canton {src : Source} {inForce : Nat} (canton : String) (hj : src.jurisdiction = .canton canton) :
    GenuineConflict (openBan src inForce) limit :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      .untilRemedied, Or.inr rfl, by show ¬ (7 ≤ 6); decide⟩,
    unsettled_of_order_ne (by show src.jurisdiction ≠ .fbih; rw [hj]; exact Jurisdiction.noConfusion) id id⟩

/-- Whatever longest duration is taken, a ban until the defects are removed can outlast it. -/
theorem no_longest_duration (n : Nat) : ∃ c : Case, n < runs c .untilRemedied :=
  ⟨{ witness with monthsToRemedy := n + 1 }, Nat.lt_succ_self n⟩

/-- Where the defects are removed within six months, nothing collides. -/
theorem no_collision_if_remedied_in_time (src : Source) (inForce : Nat) (c : Case) (h : c.monthsToRemedy ≤ 6) :
    ¬ Collide (openBan src inForce) limit c := by
  intro ⟨_, _, d, hd, hn⟩
  cases hd with
  | inl e => subst e; exact hn (Nat.zero_le 6)
  | inr e => subst e; exact hn h

/-! ## Readings not taken -/

/-- The cantonal ban with the federal limit read into it. -/
def cappedBan (src : Source) (inForce : Nat) : Norm Case Decision :=
  { openBan src inForce with deontic := .permission fun _ d => d = .noBan ∨ d = .untilRemediedAtMost 6 }

/-- On that reading nothing collides. -/
theorem no_conflict_if_capped (src : Source) (inForce : Nat) : ¬ GenuineConflict (cappedBan src inForce) limit := by
  intro ⟨c, ⟨_, _, d, hd, hn⟩, _⟩
  cases hd with
  | inl e => subst e; exact hn (Nat.zero_le 6)
  | inr e => subst e; exact hn (Nat.min_le_right _ _)

/-- The federal limit if it reached this ban only when `reaches` (an additional kind of measure, or the six months for other restrictions only). -/
def limitIf (reaches : Bool) : Norm Case Decision :=
  { limit with scope := fun c => c.legalPerson = true ∧ reaches = true }

theorem no_conflict_if_limit_does_not_reach (n : Norm Case Decision) : ¬ GenuineConflict n (limitIf false) :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.2.1.1.2

/-! ## Kanton 10 -/

def cantonalSource : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji",
    gazette := "Narodne novine Hercegbosanske županije 8/09", article := "čl. 72 st. 3" }

/-- Kanton 10, čl. 72 st. 3 (quoted above). -/
def cantonal : Norm Case Decision := openBan cantonalSource 20091031

/-- The witness in words: a preschool institution, a legal person, went on working after it was found to lack the required rooms; the court fines
it and bans its work until the defects are removed, and seven months later they are not. Čl. 72 st. 3 allows the ban to run on; ZP čl. 32
st. 4 allows at most six months. -/
theorem conflict : GenuineConflict cantonal limit :=
  genuine_of_canton "10" rfl

end BihLaw.Findings.Bih1774
