import BihLaw.Defeasible

/-!
# BIH-4285: six months of residence for the permanent allowance in Unsko-sanski kanton

* FBiH Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom (FZ; Službene novine Federacije BiH 36/99 to
  16/23) čl. 22 st. 1: 'Pravo na stalnu novčanu i drugu materijalnu pomoć imaju lica i porodice, pod sljedećim uvjetima: 1) da su nesposobni za rad,
  odnosno spriječeni u ostvarivanju prava na rad, 2) da nemaju dovoljno prihoda za izdržavanje, 3) da nemaju članova porodice koji su po zakonu obavezni
  da ih izdržavaju ili ako ih imaju, da ta lica nisu u mogućnosti da izvršavaju obavezu izdržavanja.' St. 2: 'Pravo na pomoć iz stava 1. ovog člana
  ostvaruje se kod nadležnog organa općine na čijem području lice i porodica imaju prebivalište.'
* Unsko-sanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KZ; Službeni glasnik Unsko-sanskog kantona
  9/26 – prečišćeni tekst, 13/26) čl. 111: 'Prava iz ovog Zakona, izuzev prava utvrđenih po osnovu propisa o radu mogu ostvariti lica koja imaju
  prebivalište, odnosno boravište u Kantonu, najkraće šest mjeseci.'

**The allowance is a right of KZ too** (KZ čl. 4 item 1, 5 a, 10 st. 1, 12, 13: amount, conditions, procedure), and no right 'po osnovu propisa o radu'.
So KZ čl. 111 reaches it, and the person cannot claim the federal allowance beside it.

**The reading of FZ čl. 19 st. 2** is that of BIH-2125 to 2127: 'Propisom kantona utvrđuju se … uvjeti i postupak za sticanje tih prava …, ukoliko to nije
uređeno ovim zakonom.' FZ čl. 22 itself says under which conditions the right belongs to a person, so the canton cannot add one that takes it away. Nothing in
KZ speaks against using it here: KZ čl. 1 regulates 'u skladu sa' FZ and 'pobliže', čl. 6 st. 1 and 10 st. 1 give the right under the conditions of both laws.
If čl. 22 were only a minimum, nothing would collide (`no_collision_if_minimum`).

**What the six months measure.** 'U Kantonu' stands after both words and the time after a comma, so 'najkraće šest mjeseci' is read with both. This is an
inference; if the time belonged to the stay alone, as decided for Tuzlanski kanton from the amending law (BIH-4383), nothing would collide
(`no_collision_if_stay_only`). The text of 2000 (5/00), which could show how the words came in, has no readable text in the corpus.

**Priority.** Two legal orders; no clause by which the federal law yields to a cantonal condition once the matter is regulated.
-/

namespace BihLaw.Findings.Bih4285

open BihLaw

/-- A person, with the household, who claims the permanent allowance ('stalna novčana pomoć'). Shared with BIH-4286 and BIH-4287. -/
structure Applicant where
  /-- A citizen of BiH (FZ čl. 7 st. 4). -/
  citizen : Bool
  /-- Finally convicted of one of the crimes named in FZ čl. 7 st. 1. -/
  convictedOfListedCrime : Bool
  /-- Uses or can use the same right under other regulations (FZ čl. 7 st. 2). -/
  sameRightElsewhere : Bool
  /-- In social need (FZ čl. 11 st. 2) and in one of the groups of FZ čl. 12 st. 1. -/
  beneficiary : Bool
  /-- Residence ('prebivalište') in a municipality of the canton at the time of the claim (FZ čl. 22 st. 2). -/
  resident : Bool
  /-- Full months of that residence up to the claim. -/
  monthsResident : Nat
  /-- Full months of stay ('boravište') in the canton up to the claim. -/
  monthsStay : Nat
  /-- No residence anywhere can be established (KZ čl. 121 st. 3). -/
  residenceUnknown : Bool
  /-- Unfit for work or prevented from exercising the right to work: one of the cases of FZ čl. 23 (KZ čl. 8). -/
  unfitForWork : Bool
  /-- The household's income per month that counts (FZ čl. 27, KZ čl. 14), in fening. -/
  income : Nat
  /-- The least income of the household regarded as enough for maintenance (FZ čl. 25, KZ čl. 12), in fening. -/
  enough : Nat
  /-- There is a family member obliged by law to maintain the person and able to do so (FZ čl. 22 st. 1 item 3, KZ čl. 15). -/
  maintainedByFamily : Bool
  /-- The applicant owns or possesses a motor vehicle (KZ čl. 10 st. 4). -/
  ownVehicle : Bool
  /-- The other members of the household. -/
  otherMembers : Nat
  /-- Those of them who own or possess a motor vehicle (KZ čl. 10 st. 4). -/
  otherMembersWithVehicle : Nat
  /-- The applicant owns a house or flat (KZ čl. 10 st. 3). -/
  ownsDwelling : Bool

inductive Act where
  /-- The right to the permanent allowance is exercised: recognised on request and paid. -/
  | exercise
  | goWithout
  deriving DecidableEq, Repr

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službeni glasnik Unsko-sanskog kantona 9/26 – prečišćeni tekst, 13/26", article := article }

/-- FZ čl. 22 (quoted above). Conditions encoded: a beneficiary of FZ čl. 11 and 12, the three of st. 1, residence in a municipality of the canton (st. 2),
and `extra`, the conditions a canton may add: none on the reading adopted. Exceptions: FZ čl. 7 st. 1, 2 and 4. -/
def allowanceWith (extra : Applicant → Prop) : Norm Applicant Act :=
  { source := federal "čl. 22"
    scope := fun s => (s.beneficiary = true ∧ s.resident = true ∧ s.unfitForWork = true ∧ s.income < s.enough ∧ s.maintainedByFamily = false) ∧ extra s
    exceptions :=
      [ { source := federal "čl. 7 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 7 st. 2", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 7 st. 4", holds := fun s => s.citizen = false } ]
    deontic := .permission fun _ a => a = .exercise }

/-- The reading adopted: FZ čl. 22 regulates the conditions. -/
def allowance : Norm Applicant Act := allowanceWith fun _ => True

/-- When the federal right governs a situation on the reading adopted. -/
theorem allowance_applies {s : Applicant} (hg : s.beneficiary = true) (hr : s.resident = true) (hu : s.unfitForWork = true) (hi : s.income < s.enough)
    (hm : s.maintainedByFamily = false) (hc : s.convictedOfListedCrime = false) (he : s.sameRightElsewhere = false)
    (hb : s.citizen = true) : allowance.applies s := by
  refine ⟨⟨⟨hg, hr, hu, hi, hm⟩, trivial⟩, ?_⟩
  intro e h
  simp only [allowance, allowanceWith, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h <;> subst h <;> simp_all

/-- What the six months of KZ čl. 111 measure. -/
inductive SixMonths where
  /-- residence or stay, either for six months (the reading adopted) -/
  | both
  /-- the stay only; residence is enough at once -/
  | stayOnly
  deriving DecidableEq, Repr

def LongEnough : SixMonths → Applicant → Prop
  | .both, s => (s.resident = true ∧ 6 ≤ s.monthsResident) ∨ 6 ≤ s.monthsStay
  | .stayOnly, s => s.resident = true ∨ 6 ≤ s.monthsStay

/-- KZ čl. 111 (quoted above). It governs every claim for the allowance in the canton. Compliant: the right is exercised only after six months of residence
or stay. Exception: KZ čl. 121 st. 3, a person whose residence cannot be established. KZ čl. 121 st. 1 (help to persons from another canton, and return to
their residence) does not reach a person whose residence is now in the canton. -/
def sixMonths (r : SixMonths) : Norm Applicant Act :=
  { source := cantonal "čl. 111"
    scope := fun _ => True
    exceptions := [{ source := cantonal "čl. 121 st. 3", holds := fun s => s.residenceUnknown = true }]
    deontic := .duty fun s a => a = .exercise → LongEnough r s }

/-- Witness: a citizen of 70 living alone, without relatives and with an income of 50 KM a month where 150 KM are regarded as enough, who moved from Zenica to
Bihać three months ago, never stayed in the canton before and has residence only there. No vehicle, no dwelling. -/
def witness : Applicant :=
  { citizen := true, convictedOfListedCrime := false, sameRightElsewhere := false, beneficiary := true, resident := true, monthsResident := 3,
    monthsStay := 3, residenceUnknown := false, unfitForWork := true, income := 5000, enough := 15000, maintainedByFamily := false,
    ownVehicle := false, otherMembers := 0, otherMembersWithVehicle := 0, ownsDwelling := false }

/-- The federal conditions are met and the person has residence in Bihać, so the federal law gives the right; the canton refuses it until six months have
passed. -/
theorem conflict : GenuineConflict allowance (sixMonths .both) :=
  ⟨witness, ⟨allowance_applies rfl rfl rfl (by decide) rfl rfl rfl rfl,
      ⟨trivial, by intro e h; cases List.mem_singleton.1 h; exact fun h => Bool.noConfusion h⟩,
      .exercise, rfl, fun h => by
        rcases h rfl with h | h
        · exact absurd h.2 (by decide)
        · exact absurd h (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if FZ čl. 22 were only a minimum, so that the right belonged to those who also meet the canton's condition, nothing would collide. -/
theorem no_collision_if_minimum (r : SixMonths) (s : Applicant) : ¬ Collide (allowanceWith (LongEnough r)) (sixMonths r) s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ha.1.2

/-- Control: if the six months belonged to the stay only, nothing would collide, as the federal right asks for residence. -/
theorem no_collision_if_stay_only (s : Applicant) : ¬ Collide allowance (sixMonths .stayOnly) s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Or.inl ha.1.1.2.1

/-- Control: after six months of residence or stay nothing collides. -/
theorem no_collision_after_six_months (s : Applicant) (h : LongEnough .both s) : ¬ Collide allowance (sixMonths .both) s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

end BihLaw.Findings.Bih4285
