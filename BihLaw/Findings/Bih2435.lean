import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-2435: refund to an investor in Bosansko-podrinjski kanton who developed building land later used by others, before the judgment U-64/17: by exempting him from the fee for the use of building land (Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde čl. 61 st. 4) vs nobody may be exempted from it (FBiH Zakon o građevinskom zemljištu, 67/05, čl. 63 st. 6)

Formalized in MH-1835, one of three cantons with the same pattern (BIH-2433, 2434, 2435).

Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26):
* čl. 61 st. 3: 'Investitoru koji je uložio vlastita sredstva za uređenje građevinskog zemljišta na određenoj lokaciji na kojoj je naknadno
  predviđeno građenje za potrebe drugih investitora, priznat će se pravo na povrat uloženih sredstava.'
* čl. 61 st. 4: 'Iznos povrata uloženih sredstava iz prethodnog stava će biti umanjen za iznos koji se računa za izgrađenu korisnu površinu
  objekta. Povrat ovih sredstava će se obaviti kroz umanjenje ili oslobađanje od obaveze uplate naknade za korištenje građevinskog zemljišta za
  određeni vremenski period.'
* čl. 59 st. 1: 'Uređenje građevinskog zemljišta finansira se iz budžeta jedinice lokalne samouprave, naknada za uređenje, korištenje i pogodnost
  građevinskog zemljišta - u skladu sa Zakonom o građevinskom zemljištu, …'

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
* the words are 'oslobađanje od obaveze uplate', the very act ZGZ čl. 63 st. 6 forbids ('osloboditi obaveze plaćanja'); neither set-off nor an amount to be
  settled is mentioned, and the exemption runs 'for a certain time', not until the sum is used up;
* where the federal law lets own development of the land count, it says so and for another fee, the one for development (čl. 72 st. 2).

**Does čl. 59 st. 1 keep the federal ban in place?** (`Other`) It has development financed from the fees 'u skladu sa' the federal law. This
shows that the fee waived is the federal one. It is read as speaking of the financing only (`.financingOnly`): čl. 61 st. 4 orders the exemption two
articles later, for this very fee, and names no limit from the federal law; read as taking over the ban too, the reference would leave the words
'ili oslobađanje' without a case. On that other reading (`.wholeRegime`) nothing collides (`no_collision_if_reference_keeps_ban`).

**Only the permission.** The refund may also be a reduction of the fee. Whether čl. 63 st. 6 forbids that too is open; it is taken here as allowed, so
a municipality that only reduces the fee honours both (`reduction_honours_both`), and no clash of two duties is claimed.

**Time.** Only facts from the publication of 67/05 (30. 11. 2005; its čl. 97 names an earlier day, not used here) to the day before the judgment
was published (94/18, 23. 11. 2018) are in the scope of the federal norm. A law found unconstitutional is not applied 'од дана објављивања
пресуде' (Zakon o postupku pred Ustavnim sudom FBiH, 6/95, 37/03, čl. 40 st. 1), so until then these provisions applied; whether the Court
kept them longer (čl. 40 st. 3, at most six months) is not known and not needed.

**Priority.** Two legal orders; the federal law is the higher one, which names the norm to apply without settling the pair (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih2435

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
  /-- the reference speaks of the financing only -/
  | financingOnly
  /-- it takes over the whole federal regime of the fee, the ban included -/
  | wholeRegime
  deriving Repr, DecidableEq

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26", article }

def fedSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine (67/05)",
    gazette := "Službene novine Federacije BiH 67/05", article }

/-- čl. 59 st. 1 (quoted above), by its reading. -/
def limit (o : Other) : Exception Case :=
  { source := cantonSrc "čl. 59 st. 1", holds := fun s => s.townLand = true ∧ o = .wholeRegime }

/-- čl. 61 st. 4 with the paragraph on the right to a refund (quoted above). Conditions encoded: a refund is due; the investor owes the fee for use;
the law is in force (1. 1. 2014: the law is in force since 6. 1. 2010, but the text read is the consolidated one of 2013, so earlier facts are left out). Allowed: to exempt him from the fee or reduce it; on the other reading,
to set it off. -/
def refundByFee (w : Way) (o : Other) : Norm Case Decision :=
  { source := cantonSrc "čl. 61 st. 4"
    enacted := 20100106
    scope := fun s => s.refundDue = true ∧ s.owesFee = true ∧ s.date ≥ ⟨2014, 1, 1⟩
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

/-- May 2017: the development is finished, others build there, and the investor, a user of town building land, owes the fee for its use. -/
def witness : Case := { date := ⟨2017, 5, 2⟩, refundDue := true, townLand := true, owesFee := true, revision := false }

theorem canton_applies : (refundByFee .exemption .financingOnly).applies witness := by
  refine ⟨⟨rfl, rfl, by decide⟩, ?_⟩
  intro e he h
  rw [List.mem_singleton.1 he] at h
  exact Other.noConfusion h.2

theorem federal_applies : nobodyExempt.applies witness := by
  refine ⟨⟨rfl, rfl, by decide, by decide⟩, ?_⟩
  intro e he h
  rw [List.mem_singleton.1 he] at h
  exact Bool.noConfusion h

/-- The witness in words: in May 2017 a municipality of the canton refunds an investor who developed a site on which others then built, by exempting him
for two years from the fee for the use of his town building land. The cantonal law names this way of refund; the federal law, which set the
fee, lets nobody be exempted from it, and the case is none of čl. 90 and 91. -/
theorem conflict : GenuineConflict (refundByFee .exemption .financingOnly) nobodyExempt :=
  ⟨witness, ⟨canton_applies, federal_applies, .exempt, Or.inl rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control, the reading not taken: a set-off frees nobody of the fee. -/
theorem no_collision_if_set_off (o : Other) (s : Case) : ¬ Collide (refundByFee .setOff o) nobodyExempt s := by
  intro ⟨_, _, d, hd, hn⟩
  have hd' : d = .setOff := hd
  subst hd'
  exact hn (fun h => Decision.noConfusion h)

/-- Control, the reading not taken: the reference to the federal law keeps its ban in place. -/
theorem no_collision_if_reference_keeps_ban (w : Way) (s : Case) : ¬ Collide (refundByFee w .wholeRegime) nobodyExempt s := by
  intro ⟨⟨_, hx⟩, ⟨hf, _⟩, _⟩
  exact hx _ (List.Mem.head _) ⟨hf.1, rfl⟩

/-- Control: a reduction of the fee is allowed by the canton and, as čl. 63 st. 6 is read here, not forbidden by the Federation. -/
theorem reduction_honours_both (s : Case) :
    (∀ p, (refundByFee .exemption .financingOnly).deontic = .permission p → p s .reduce) ∧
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

end BihLaw.Findings.Bih2435
