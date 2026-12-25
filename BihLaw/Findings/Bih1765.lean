import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1765: ban on running adult education programmes for one to three years (BPK Zakon o obrazovanju odraslih čl. 77 st. 5) vs a ban on a legal person's activity of at most six months (FBiH Zakon o prekršajima čl. 32 st. 4)

Formalized in MH-1283. This module also holds what its twins BIH-1766 (KS), BIH-1771 (USK), BIH-1772 (ŽZH) and BIH-1773 (ZDK) share: the
situation type, the federal limit, the shape of the cantonal ban and the general theorems.

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 changed none of the
articles quoted here).
* čl. 12 st. 1: misdemeanours and their sanctions may be laid down by the laws of the Federation and of the cantons. St. 2: 'Organi ovlašteni
  za donošenje propisa o prekršajima mogu propisivati samo kazne i zaštitne mjere predviđene ovim zakonom i u granicama koje određuje ovaj zakon.'
* čl. 28 st. 2: 'Za prekršaj se mogu propisati sljedeće zaštitne mjere: … 2) zabrana vršenja poziva, djelatnosti ili dužnosti, …' St. 3: 'Zakonima
  koji propisuju prekršaje mogu se odrediti dodatne vrste zaštitnih mjera, s tim da svaka zaštitna mjera koja nije predmet direktnog
  izvršenja od organa vlasti mora biti uvjetovana dobrovoljnim pristankom okrivljenog …'
* čl. 32 st. 4: 'Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti ili narediti zatvaranje poslovnih prostorija ili
  nametnuti druga ograničenja u vršenju djelatnosti pravnom licu u periodu do šest mjeseci koja se ukažu odgovarajućim u sprečavanju budućeg
  činjenja prekršaja.'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The cantonal law.** Закон о образовању одраслих Босанско-подрињског кантона Горажде, Službene novine Bosansko-podrinjskog kantona Goražde 5/15,
12/19, 7/26 (amendments applied in `corpus/`; they do not touch čl. 77), in force 21. 5. 2015.
* čl. 77 st. 5: 'За прекршаје из ставова (1) и (2) овог члана институцији може се изрећи и заштитна мјера забране извођења програма у
  трајању од једне до три године.' St. 3 (public money used for other purposes) is not among them.
* čl. 18 st. 6: the organiser of adult education is entered in the court or another register 'и даном уписа стиче статус правног лица'.
  Čl. 13 st. 1 tač. б also names a 'подузетник', who may be a natural person; the federal limit asks for a legal person, and the witness is one.

**Is the ban on programmes an additional kind of measure (ZP čl. 28 st. 3)? No.**
* 'Dodatne vrste' are kinds the list of st. 2 does not have. St. 2 tač. 2 has the ban on performing an activity, and running adult education
  programmes is what the cantonal laws call the activity of adult education (BPK čl. 1 st. 1 tač. a 'обављање дјелатности образовања одраслих').
* If only some programmes are banned, that is one of the 'druga ograničenja u vršenju djelatnosti' of čl. 32 st. 4, under the same six months.
* A longer duration is not another kind: čl. 30 speaks of 'najvišu zakonsku granicu trajanja te vrste zaštitne mjere', a limit that belongs to
  the kind. Otherwise each law could leave the limits of čl. 12 st. 2 by renaming a listed measure.
The other reading is kept as a control: on it the limit does not reach the ban and nothing collides (`no_conflict_if_additional_kind`).

**What the six months govern.** 'U periodu do šest mjeseci' stands after the third of three alternatives. It is read with all three: they share
one verb and one addressee, and a limit on the lesser restrictions alone would leave the total ban with no longest duration, against čl. 12 st. 2
and čl. 30. If it went with the third only, and the ban on programmes were a case of the first, nothing would collide
(`no_conflict_if_limit_only_for_restrictions`).

Modelling choices.
* Conduct: the court's decision on the ban, in months (a year is twelve).
* The cantonal norm is a permission ('може се изрећи'); it allows no ban under a year. The federal norm bounds what the court may impose, so it is
  the duty to impose no longer ban. Leaving the ban out honours both (`no_ban_honours_both`); the finding is that every ban the canton
  allows is over the federal limit (`every_cantonal_ban_too_long`).
* The words 'koja se ukažu odgovarajućim …' only narrow further what the court may impose; leaving them out is in favour of no conflict.
* `paragraph` is the paragraph of the canton's penal article (named in each `Source`) under which the offence falls.

**Priority.** Two legal orders, so neither the later nor the special law prevails; no cantonal clause yields. ZP čl. 113 st. 2 is written as
`overrides`, which has effect only within one order; `docs/method/conflicts.md` ("Čl. 113 of the FBiH misdemeanour law") keeps a cantonal law
outside the limits as a finding.
-/

namespace BihLaw.Findings.Bih1765

open BihLaw

/-- An accused whom the misdemeanour court finds responsible for an offence of the canton's adult education law. -/
structure Case where
  /-- 'okrivljeno pravno lice' (ZP čl. 32 st. 4). -/
  legalPerson : Bool
  /-- The organiser or institution of adult education, not the responsible person in it. -/
  organiser : Bool
  /-- The paragraph of the canton's penal article that lays the offence down. -/
  paragraph : Nat
  deriving Repr

/-- What the court does about running the programmes. -/
inductive Decision where
  | noBan
  | ban (months : Nat)
  deriving Repr, DecidableEq

/-! ## The federal limit -/

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 32 st. 4" }

/-- ZP čl. 32 st. 4 with čl. 12 st. 2 (quoted above). Condition: the accused found responsible is a legal person. Compliant: no ban, or one of
at most six months. It overrides contrary laws in the Federation (čl. 113 st. 2). -/
def limit : Norm Case Decision :=
  { source := federalSource
    enacted := 20140814
    scope := fun c => c.legalPerson = true
    overrides := fun src => src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧
      src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ d => ∀ m, d = .ban m → m ≤ 6 }

/-! ## The shape of the cantonal ban -/

/-- 'Za prekršaje iz stava … može se izreći zaštitna mjera zabrane izvođenja programa u trajanju od … do …'. Conditions: an organiser of adult
education, an offence of one of the paragraphs `ps`. Allowed: no ban, or one of `lo` to `hi` months. -/
def programmeBan (src : Source) (inForce : Nat) (ps : List Nat) (lo hi : Nat) : Norm Case Decision :=
  { source := src
    enacted := inForce
    scope := fun c => c.organiser = true ∧ c.paragraph ∈ ps
    deontic := .permission fun _ d => d = .noBan ∨ ∃ m, d = .ban m ∧ lo ≤ m ∧ m ≤ hi }

/-- A cantonal ban whose shortest duration is over six months is in genuine conflict with the federal limit. The witness is a legal person that
organises adult education and committed an offence of paragraph `p`; the court imposes the shortest ban. -/
theorem genuine_of_canton {src : Source} {inForce : Nat} {ps : List Nat} {lo hi : Nat} (canton : String)
    (hj : src.jurisdiction = .canton canton) (p : Nat) (hp : p ∈ ps) (hlo : 6 < lo) (hhi : lo ≤ hi) :
    GenuineConflict (programmeBan src inForce ps lo hi) limit :=
  ⟨{ legalPerson := true, organiser := true, paragraph := p },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, hp⟩, Norm.applies_of_no_exceptions rfl rfl,
      .ban lo, Or.inr ⟨lo, rfl, Nat.le_refl _, hhi⟩, fun h => Nat.not_le_of_lt hlo (h lo rfl)⟩,
    unsettled_of_order_ne (by show src.jurisdiction ≠ .fbih; rw [hj]; exact Jurisdiction.noConfusion) id id⟩

/-- Not one ban in such a range is within the federal limit. -/
theorem every_ban_too_long {lo hi m : Nat} (hlo : 6 < lo) (h : lo ≤ m ∧ m ≤ hi) : ¬ m ≤ 6 := by
  omega

/-! ## Readings not taken -/

/-- The two questions on the federal text. -/
structure Reading where
  /-- The ban on programmes is the ban on an activity of ZP čl. 28 st. 2 tač. 2, or a restriction on it, not an additional kind (st. 3). -/
  listedKind : Bool
  /-- 'u periodu do šest mjeseci' covers the ban on programmes, not only restrictions of another sort. -/
  limitCoversBan : Bool

/-- The federal limit under a reading. -/
def limitUnder (r : Reading) : Norm Case Decision :=
  { limit with scope := fun c => c.legalPerson = true ∧ r.listedKind = true ∧ r.limitCoversBan = true }

/-- The reading taken gives the limit above. -/
theorem reading_taken (c : Case) : (limitUnder ⟨true, true⟩).scope c ↔ limit.scope c :=
  ⟨fun h => h.1, fun h => ⟨h, rfl, rfl⟩⟩

/-- If the ban on programmes were an additional kind of measure (čl. 28 st. 3), nothing would collide. -/
theorem no_conflict_if_additional_kind (b : Bool) (n : Norm Case Decision) : ¬ GenuineConflict n (limitUnder ⟨false, b⟩) :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.2.1.1.2.1

/-- If the six months bounded only the other restrictions, and the ban on programmes were none, nothing would collide. -/
theorem no_conflict_if_limit_only_for_restrictions (b : Bool) (n : Norm Case Decision) :
    ¬ GenuineConflict n (limitUnder ⟨b, false⟩) :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.2.1.1.2.2

/-! ## Bosansko-podrinjski kanton -/

def cantonalSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Закон о образовању одраслих Босанско-подрињског кантона Горажде",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/15, 12/19, 7/26", article := "čl. 77 st. 5" }

/-- BPK čl. 77 st. 5 (quoted above). Conditions: an institution of adult education, an offence of st. 1 or 2. Allowed: no ban, or one of one to
three years. -/
def cantonal : Norm Case Decision := programmeBan cantonalSource 20150521 [1, 2] 12 36

/-- The witness in words: an adult education institution, a legal person, charges participants for primary education (čl. 77 st. 2 tač. c) and the
court bans it from running programmes for one year. BPK čl. 77 st. 5 allows that; ZP čl. 32 st. 4 allows at most six months. -/
theorem conflict : GenuineConflict cantonal limit :=
  genuine_of_canton "Bosansko-podrinjski" rfl 2 (by decide) (by decide) (by decide)

/-- Every ban čl. 77 st. 5 allows is over the federal limit. -/
theorem every_cantonal_ban_too_long (m : Nat) (h : 12 ≤ m ∧ m ≤ 36) : ¬ m ≤ 6 :=
  every_ban_too_long (by decide) h

/-- Leaving the ban out is allowed by the canton and keeps the federal limit: the conflict is about the bans the canton allows. -/
theorem no_ban_honours_both : (Decision.noBan = .noBan ∨ ∃ m, Decision.noBan = .ban m ∧ 12 ≤ m ∧ m ≤ 36) ∧
    ∀ m, Decision.noBan = .ban m → m ≤ 6 :=
  ⟨Or.inl rfl, fun _ h => Decision.noConfusion h⟩

end BihLaw.Findings.Bih1765
