import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-2433: refund to an investor in Hercegovačko-neretvanski kanton who developed building land later used by others, before the judgment U-64/17: by exempting him from the fee for the use of building land (Zakon o prostornom uređenju čl. 65 st. 8) vs nobody may be exempted from it (FBiH Zakon o građevinskom zemljištu, 67/05, čl. 63 st. 6)

Formalized in MH-1835, one of three cantons with the same pattern (BIH-2433, 2434, 2435).

Zakon o prostornom uređenju (Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25):
* čl. 65 st. 6: 'Investitoru, koji je vlastitim sredstvima obavio uređenje zemljišta za gradnju na određenoj lokaciji na kojoj je nakadno
  predviđena gradnja za potrebe drugih investitora, priznat će se pravo povrata uoženih sredstava.' (st. 7: less his own share)
* čl. 65 st. 8: 'Povrat sredstava iz prethodnog stavka obavit će se neposredno kada se uređenje lokaliteta okonča kroz umanjenje ili osobađanje
  od obveze uplate nadoknade za korištenje zemljišta za gradnju za određeno vremensko razdoblje.' (misprints as printed)

FBiH Zakon o građevinskom zemljištu as in 67/05 (ZGZ; the excerpt kept for facts before the judgment U-64/17):
* čl. 63 st. 1: 'Naknada za dodijeljeno gradsko građevinsko zemljište, naknada za uređenje gradskog građevinskog zemljišta i naknada za korištenje
  gradskog građevinskog zemljišta utvrđuje se prema osnovama i mjerilima propisanim ovim zakonom i odlukom općinskog vijeća.'
* čl. 63 st. 6: 'Niko se ne može osloboditi obaveze plaćanja naknade utvrđene ovim zakonom, osim u slučajevima predviđenim čl. 90. i 91. ovog
  zakona, te se ovim stavljaju van snage sve odluke, uredbe i drugi propisi koje su u suprotnosti sa ovim zakonom.'
* čl. 73 st. 1: the council's decision introduces the fee for use; čl. 75 st. 1: its debtors are owners, holders and users of the land.
* čl. 90, 91: replacement land and allotment after the revision of old allotments. A refund for development is neither.

**Exemption or set-off?** (`Way`) The municipality owes the investor money, and he owes it the fee. The refund could be read as setting one debt off
against the other: then the fee is paid with the municipality's debt and nobody is freed of it (`no_collision_if_set_off`). It is read as an
exemption (`.exemption`), on these grounds:
* the words are 'osobađanje od obveze uplate', the very act ZGZ čl. 63 st. 6 forbids ('osloboditi obaveze plaćanja'); neither set-off nor an amount to be
  settled is mentioned, and the exemption runs 'for a certain time', not until the sum is used up;
* where the federal law lets own development of the land count, it says so and for another fee, the one for development (čl. 72 st. 2).

**Has the clause of čl. 63 st. 6 ended the cantonal rule?** (`Other`) It puts contrary 'odluke, uredbe i drugi propisi' out of force, and the
cantonal law (2004) is older than 67/05. It is read as not ending it (`.stands`), on these grounds:
* the list names decisions and decrees; a law of a canton is not named, and it belongs to another legal order. A federal clause against contrary
  acts is read across the two orders as naming the norm to apply, not as settling (`docs/method/conflicts.md`, čl. 113; BIH-0930, for a clause of the
  federal revenue law against čl. 66 of this same cantonal law);
* the canton's assembly kept čl. 65 through the amending law 4/14, and nothing in its text marks the paragraph as ended.
On the other reading (`.endsRule`) the paragraph stopped applying with 67/05 and nothing collides (`no_collision_if_clause_ended`).
The canton's law does not refer to the federal one; its fee is read as the same fee, since both are for the use of building land and go to the
local units.

**Only the permission.** The refund may also be a reduction of the fee. Whether čl. 63 st. 6 forbids that too is open; it is taken here as allowed, so
a municipality that only reduces the fee honours both (`reduction_honours_both`), and no clash of two duties is claimed.

**Time.** Only facts from the publication of 67/05 (30. 11. 2005; its čl. 97 names an earlier day, not used here) to the day before the judgment
was published (94/18, 23. 11. 2018) are in the scope of the federal norm. A law found unconstitutional is not applied 'од дана објављивања
пресуде' (Zakon o postupku pred Ustavnim sudom FBiH, 6/95, 37/03, čl. 40 st. 1), so until then these provisions applied; whether the Court
kept them longer (čl. 40 st. 3, at most six months) is not known and not needed.

**Priority.** Two legal orders; the federal law is the higher one, which names the norm to apply without settling the pair (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih2433

open BihLaw

/-- An investor in a municipality of the canton, and the fee for the use of building land. -/
structure Case where
  /-- the day of the municipality's decision on the refund -/
  date : Date
  /-- he developed the land at his own cost, building for other investors was planned there later, the development is finished, and a sum is left
  after his own share is taken off -/
  refundDue : Bool
  /-- the land is 'gradsko građevinsko zemljište' -/
  townLand : Bool
  /-- the council has introduced the fee for use and he is a debtor of it (ZGZ čl. 73 st. 1, čl. 75 st. 1) -/
  owesFee : Bool
  /-- the case is one of ZGZ čl. 90 or 91 (revision of an old allotment) -/
  revision : Bool
  deriving Repr

/-- What the municipality does about the fee. -/
inductive Decision where
  /-- he is freed of the duty to pay it, for a time -/
  | exempt
  | reduce
  /-- it is set off against the municipality's debt and so counts as paid -/
  | setOff
  | chargeInFull
  deriving Repr, DecidableEq

/-- How the cantonal words on the way of the refund are read. -/
inductive Way where
  | exemption
  | setOff
  deriving Repr, DecidableEq

/-- The second doubt of the header. -/
inductive Other where
  /-- the cantonal rule went on applying -/
  | stands
  /-- the clause of ZGZ čl. 63 st. 6 ended it -/
  | endsRule
  deriving Repr, DecidableEq

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article }

def fedSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine (67/05)",
    gazette := "Službene novine Federacije BiH 67/05", article }

/-- ZGZ čl. 63 st. 6, 'te se ovim stavljaju van snage …' (quoted above), by its reading. -/
def limit (o : Other) : Exception Case :=
  { source := fedSrc "čl. 63 st. 6", holds := fun s => s.date ≥ ⟨2005, 11, 30⟩ ∧ o = .endsRule }

/-- čl. 65 st. 8 with the paragraph on the right to a refund (quoted above). Conditions encoded: a refund is due; the investor owes the fee for use;
the law is in force (16. 6. 2004, the eighth day after publication (čl. 94)). Allowed: to exempt him from the fee or reduce it; on the other reading,
to set it off. -/
def refundByFee (w : Way) (o : Other) : Norm Case Decision :=
  { source := cantonSrc "čl. 65 st. 8"
    enacted := 20040616
    scope := fun s => s.refundDue = true ∧ s.owesFee = true ∧ s.date ≥ ⟨2004, 6, 16⟩
    exceptions := [limit o]
    deontic := .permission fun _ d =>
      match w with
      | .exemption => d = .exempt ∨ d = .reduce
      | .setOff => d = .setOff }

/-- ZGZ čl. 63 st. 6 with st. 1, čl. 73 st. 1 and čl. 75 st. 1 (quoted above). Conditions encoded: town building land; a fee of this law owed for its
use; the time described in the header. Exception: the cases of čl. 90 and 91. Compliant: the debtor is not exempted. -/
def nobodyExempt : Norm Case Decision :=
  { source := fedSrc "čl. 63 st. 6"
    scope := fun s => s.townLand = true ∧ s.owesFee = true ∧ s.date ≥ ⟨2005, 11, 30⟩ ∧ s.date < ⟨2018, 11, 23⟩
    exceptions := [{ source := fedSrc "čl. 90, 91", holds := fun s => s.revision = true }]
    deontic := .duty fun _ d => d ≠ .exempt }

/-- March 2012: the development is finished, others build there, and the investor, a user of town building land, owes the fee for its use. -/
def witness : Case := { date := ⟨2012, 3, 1⟩, refundDue := true, townLand := true, owesFee := true, revision := false }

theorem canton_applies : (refundByFee .exemption .stands).applies witness := by
  refine ⟨⟨rfl, rfl, by decide⟩, ?_⟩
  intro e he h
  rw [List.mem_singleton.1 he] at h
  exact Other.noConfusion h.2

theorem federal_applies : nobodyExempt.applies witness := by
  refine ⟨⟨rfl, rfl, by decide, by decide⟩, ?_⟩
  intro e he h
  rw [List.mem_singleton.1 he] at h
  exact Bool.noConfusion h

/-- The witness in words: in March 2012 a municipality of the canton refunds an investor who developed a site on which others then built, by exempting him
for two years from the fee for the use of his town building land. The cantonal law names this way of refund; the federal law, which set the
fee, lets nobody be exempted from it, and the case is none of čl. 90 and 91. -/
theorem conflict : GenuineConflict (refundByFee .exemption .stands) nobodyExempt :=
  ⟨witness, ⟨canton_applies, federal_applies, .exempt, Or.inl rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control, the reading not taken: a set-off frees nobody of the fee. -/
theorem no_collision_if_set_off (o : Other) (s : Case) : ¬ Collide (refundByFee .setOff o) nobodyExempt s := by
  intro ⟨_, _, d, hd, hn⟩
  have hd' : d = .setOff := hd
  subst hd'
  exact hn (fun h => Decision.noConfusion h)

/-- Control, the reading not taken: the repealing clause ended the cantonal rule on the publication of 67/05. -/
theorem no_collision_if_clause_ended (w : Way) (s : Case) : ¬ Collide (refundByFee w .endsRule) nobodyExempt s := by
  intro ⟨⟨_, hx⟩, ⟨hf, _⟩, _⟩
  exact hx _ (List.Mem.head _) ⟨hf.2.2.1, rfl⟩

/-- Control: a reduction of the fee is allowed by the canton and, as čl. 63 st. 6 is read here, not forbidden by the Federation. -/
theorem reduction_honours_both (s : Case) :
    (∀ p, (refundByFee .exemption .stands).deontic = .permission p → p s .reduce) ∧
      ∀ f, nobodyExempt.deontic = .duty f → f s .reduce := by
  constructor
  · intro p hp
    cases hp
    exact Or.inr rfl
  · intro f hf
    cases hf
    exact fun h => Decision.noConfusion h

/-- Control: from the publication of the judgment on, the federal norm as in 67/05 does not govern. -/
theorem not_after_judgment (w : Way) (o : Other) (s : Case) (h : (⟨2018, 11, 23⟩ : Date) ≤ s.date) :
    ¬ Collide (refundByFee w o) nobodyExempt s :=
  fun hc => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hc.2.1.1.2.2.2 h)

end BihLaw.Findings.Bih2433
