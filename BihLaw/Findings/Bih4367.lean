import BihLaw.Defeasible

/-!
# BIH-4367: property, and property given away, as a bar to the permanent allowance in Srednjobosanski kanton

* FZ: FBiH Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom (36/99 to 16/23).
  Čl. 22 st. 1: 'Pravo na stalnu novčanu i drugu materijalnu pomoć imaju lica i porodice, pod sljedećim uvjetima: 1) da su nesposobni za rad,
  odnosno spriječeni u ostvarivanju prava na rad, 2) da nemaju dovoljno prihoda za izdržavanje, 3) da nemaju članova porodice koji su po zakonu
  obavezni da ih izdržavaju ili ako ih imaju, da ta lica nisu u mogućnosti da izvršavaju obavezu izdržavanja.' St. 2: the right is claimed in the
  municipality of residence.
* SBK: Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom (10/05 to 4/26).
  Čl. 173 st. 1: 'Za ostvarivanje prava na stalnu novčanu pomoć, … korisnik ne može biti vlasnik pokretne ili nepokretne imovine kojom može steći
  određenu imovinsku korist ili koja svojom veličinom nadilazi potrebe njegova domaćinstva, a o čemu kriterije uputom propisuje resorno
  ministarstvo.'
  St. 2: 'Lice ne može biti nosilac nekog od oblika socijalne zaštite za čije se sticanje prava uzimaju prihodi, … ako je prije podnošenja zahtjeva
  ili ostvarivanja prava na socijalnu zaštitu poklonilo svoju imovinu ili se odreklo prava na imovinu ili na naslijeđe u korist nekog od srodnika ili
  drugog lica.'

**St. 2 reaches the permanent allowance**: it is a right for which income is counted (SBK čl. 26 item 2, 30, 31, 33). The paragraph has no limit of
time or value, unlike the one of Kanton Sarajevo (BIH-2126).

**The reading of FZ čl. 19 st. 2** is that of BIH-2125 and 2126, both certified: the canton lays down the conditions of a right only 'ukoliko to nije
uređeno ovim zakonom', and čl. 22 itself says who has this right and when. For the permanent allowance FZ čl. 27 st. 1 leaves the canton the amount
and the income that counts. If the canton could add a condition, nothing would collide (`no_collision_if_canton_may_add`).

**Property is not income.** SBK čl. 31 item 8 counts income from selling or letting property, and čl. 173 bars the right beside that. SBK čl. 26 item 2
('nemaju prihoda ni imovine ili ako imaju, da nije dovoljno za izdržavanje') weighs property too, but čl. 173 does not ask whether it is enough.

**SBK čl. 178** gives the centre a claim on the estate if the right was exercised 'i pored kriterija regulisanih članom 173'. It is about recovering what
was paid and says nothing that lifts the bar, so it is no exception.

**Priority.** Two legal orders and no clause by which either gives way.

The amending law 2/06 of the cantonal law was not found; čl. 173 is taken as the corpus has it.
-/

namespace BihLaw.Findings.Bih4367

open BihLaw

/-- A person who claims the permanent allowance ('stalna novčana pomoć') in Srednjobosanski kanton. -/
structure Applicant where
  /-- A citizen of BiH (FZ čl. 7 st. 4). -/
  citizen : Bool
  /-- Finally convicted of one of the crimes named in FZ čl. 7 st. 1. -/
  convictedOfListedCrime : Bool
  /-- Uses or can use the same right under other regulations (FZ čl. 7 st. 2). -/
  sameRightElsewhere : Bool
  /-- Residence in a municipality of the canton (FZ čl. 22 st. 2, SBK čl. 165). -/
  resident : Bool
  /-- In social need and in one of the groups of FZ čl. 12 (for the old without family care: čl. 16). -/
  inSocialNeed : Bool
  /-- Unfit for work or prevented from exercising the right to work: one of the cases of FZ čl. 23. -/
  unfitForWork : Bool
  /-- Monthly income that counts, in fening. -/
  income : Nat
  /-- The monthly income regarded as enough for maintenance, in fening. -/
  enough : Nat
  /-- There is a family member obliged by law to maintain the person and able to do so. -/
  maintainedByFamily : Bool
  /-- Owns movable or immovable property. -/
  ownsProperty : Bool
  /-- Before the claim gave their property away, or renounced a right to property or an inheritance, in favour of a relative or someone else. -/
  gaveAwayOrRenounced : Bool

inductive Act where
  /-- The right to the permanent allowance is exercised: recognised on request and paid. -/
  | exercise
  | goWithout
  deriving DecidableEq

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article := article }

/-- FZ čl. 22 (quoted above), with social need (čl. 11, 12) and residence (st. 2). `extra`: conditions the canton could add; none on the reading
adopted. Exceptions: FZ čl. 7 st. 1, 2 and 4. -/
def allowanceWith (extra : Applicant → Prop) : Norm Applicant Act :=
  { source := federal "čl. 22"
    scope := fun s => (s.resident = true ∧ s.inSocialNeed = true ∧ s.unfitForWork = true ∧ s.income < s.enough ∧ s.maintainedByFamily = false) ∧ extra s
    exceptions :=
      [ { source := federal "čl. 7 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 7 st. 2", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 7 st. 4", holds := fun s => s.citizen = false } ]
    deontic := .permission fun _ a => a = .exercise }

/-- The reading adopted: FZ čl. 22 itself regulates the conditions. -/
def allowance : Norm Applicant Act := allowanceWith fun _ => True

/-- SBK čl. 173 st. 1, first case. -/
def couldBringGain : OpenTerm Applicant :=
  { term := "imovine kojom može steći određenu imovinsku korist"
    source := cantonal "čl. 173 st. 1"
    decidedBy := "the centre for social work, by criteria the cantonal ministry lays down in an instruction, under appeal and court review"
    why := "the law gives no measure of the gain and leaves the criteria to an instruction that is not in the corpus" }

/-- SBK čl. 173 st. 1, second case. -/
def exceedsNeeds : OpenTerm Applicant :=
  { term := "koja svojom veličinom nadilazi potrebe njegova domaćinstva"
    source := cantonal "čl. 173 st. 1"
    decidedBy := "the centre for social work, by criteria the cantonal ministry lays down in an instruction, under appeal and court review"
    why := "the law sets no size for a number of members and leaves the criteria to an instruction that is not in the corpus" }

/-- SBK čl. 173 st. 1 (quoted above). Conditions encoded: ownership of property of one of the two kinds ('ili'; open terms). -/
def noProperty : Norm Applicant Act :=
  { source := cantonal "čl. 173 st. 1"
    scope := fun s => s.resident = true ∧ s.ownsProperty = true ∧ (couldBringGain.Holds s ∨ exceedsNeeds.Holds s)
    deontic := .duty fun _ a => a ≠ .exercise }

/-- SBK čl. 173 st. 2 (quoted above), for the permanent allowance. Condition encoded: property given away or renounced before the claim, whenever that
was and whatever it was worth. -/
def noGift : Norm Applicant Act :=
  { source := cantonal "čl. 173 st. 2"
    scope := fun s => s.resident = true ∧ s.gaveAwayOrRenounced = true
    deontic := .duty fun _ a => a ≠ .exercise }

/-- A citizen of 70 without relatives able to maintain them, resident in Travnik, with 100 KM a month where 250 KM are regarded as enough, who fifteen years
ago gave a field to a brother and owns nothing now. -/
def donor : Applicant :=
  { citizen := true, convictedOfListedCrime := false, sameRightElsewhere := false, resident := true, inSocialNeed := true, unfitForWork := true
    income := 10000, enough := 25000, maintainedByFamily := false, ownsProperty := false, gaveAwayOrRenounced := true }

/-- The same person, who gave nothing away and lives alone in a large family house that is not let. -/
def owner : Applicant := { donor with ownsProperty := true, gaveAwayOrRenounced := false }

theorem allowance_applies {s : Applicant} (h : (allowance).scope s) (hc : s.convictedOfListedCrime = false) (he : s.sameRightElsewhere = false)
    (hb : s.citizen = true) : allowance.applies s := by
  refine ⟨h, ?_⟩
  intro e h
  simp only [allowance, allowanceWith, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h <;> subst h <;> simp_all

/-- The donor meets the three federal conditions, so the federal law gives the right; the canton refuses it for the gift, for ever. No open term. -/
theorem conflict : GenuineConflict allowance noGift :=
  ⟨donor, ⟨allowance_applies ⟨⟨rfl, rfl, rfl, by decide, rfl⟩, trivial⟩ rfl rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .exercise, rfl, fun hd => hd rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- St. 1: if the house exceeds the household's needs by the ministry's criteria, the canton refuses its owner too. Size is enough, also where nobody would
buy or rent the house. -/
theorem conflict_owner (h : exceedsNeeds.Holds owner) : GenuineConflict allowance noProperty :=
  ⟨owner, ⟨allowance_applies ⟨⟨rfl, rfl, rfl, by decide, rfl⟩, trivial⟩ rfl rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, .inr h⟩,
      .exercise, rfl, fun hd => hd rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if the canton could add the condition of st. 2 to those of FZ čl. 22, nothing would collide. -/
theorem no_collision_if_canton_may_add (s : Applicant) : ¬ Collide (allowanceWith fun s => s.gaveAwayOrRenounced = false) noGift s :=
  fun ⟨ha, hb, _⟩ => Bool.false_ne_true (ha.1.2.symm.trans hb.1.2)

/-- Control: a person who gave nothing away is untouched by st. 2. -/
theorem no_collision_without_gift (s : Applicant) (h : s.gaveAwayOrRenounced = false) : ¬ Collide allowance noGift s :=
  fun ⟨_, hb, _⟩ => Bool.false_ne_true (h.symm.trans hb.1.2)

end BihLaw.Findings.Bih4367
