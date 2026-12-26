import BihLaw.Defeasible

/-!
# BIH-3219, cross-check (MH-2404)

Independent second formalization, written from the claim and the articles only.
When a domestic producer must pay the excise on goods whose stamps it took over: by the law ten days
after the month of the first sale or delivery; by the rulebook, for stamps not returned in 180 days,
ten days after the month in which that period ended.
-/

namespace BihLaw.Findings.Bih3219CrossCheck

/-- Goods that carry excise stamps (law čl. 25 st. 1). -/
inductive Goods where
  | tobacco
  | spirits
  | wine
  | coffee
  deriving DecidableEq, Repr

/-- Stamps an excise payer took over, with the goods they are for. Months are counted from any start. -/
structure Stamps where
  goods : Goods
  /-- the holder is an excise payer who produces the goods in BiH -/
  domesticProducer : Bool
  /-- the goods are imported (then čl. 23 st. 3 sets the time of payment) -/
  imported : Bool
  takenOver : Bool
  /-- returned to the UIO within 180 days of taking over -/
  returnedIn180Days : Bool
  /-- proof that the stamps were destroyed in production (stamp rulebook čl. 22 st. 1) -/
  destructionProved : Bool
  /-- the month in which the 180 days end -/
  month180DaysEnd : Nat
  /-- the month of the first sale's invoice, or of the delivery if earlier; `none`: not yet sold -/
  firstSaleMonth : Option Nat
  deriving DecidableEq, Repr

/-- The conduct: the day on which the excise is paid. -/
structure Payment where
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

/-- Paid 'u roku od deset dana po isteku mjeseca' `m`. -/
def inTenDaysAfter (m : Nat) (p : Payment) : Prop :=
  p.month ≤ m ∨ (p.month = m + 1 ∧ p.day ≤ 10)

def lawSource : Source where
  jurisdiction := .state
  rank := .law
  act := "Zakon o akcizama u Bosni i Hercegovini"
  gazette := "Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22"
  article := "čl. 23 st. 4"

def rulebookSource : Source where
  jurisdiction := .state
  rank := .bylaw
  act := "Pravilnik o primjeni Zakona o akcizama u Bosni i Hercegovini"
  gazette := "Službeni glasnik BiH 50/09, 80/11, 48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22"
  article := "čl. 24 st. 3, čl. 25 st. 3"

/-- Stamp rulebook čl. 22 st. 1: "Obveznik
koji vrati neiskorištene i/ili oštećene akcizne markice u Upravu ili dokaže uništenje akciznih markica u
procesu proizvodnje izjavom proizvođača, ima pravo na oslobađanje od plaćanja obračunate akcize." -/
def destroyedStamps : Exception Stamps where
  source := { jurisdiction := .state, rank := .bylaw,
              act := "Pravilnik o akciznim markicama za duhanske prerađevine, alkoholna pića, voćnu prirodnu rakiju, kahvu i vino",
              gazette := "Službeni glasnik BiH 50/09, 74/14, 85/22", article := "čl. 22 st. 1" }
  holds s := s.destructionProved = true

/-- Law čl. 23 st. 4: "U slučajevima iz člana 22. stav (1) tač. c) i d) ovog zakona, za proizvode koji ne
podliježu plaćanju akcize prema stavu (3) ovog člana poreski obveznik dužan je akcizu platiti u roku od
deset dana po isteku mjeseca u kojem je došlo do izdavanja računa proizvođača pri prvoj prodaji ili u
trenutku isporuke proizvoda, ako je isporuka obavljena prije izdavanja računa." Čl. 22 c and d: the
taking over of stamps for tobacco, and for spirits, natural fruit brandy and wine (not coffee). Until
that term ends, paying later is allowed; without a sale the term has not begun. -/
def payAfterSale : Norm Stamps Payment where
  source := lawSource
  scope s := s.domesticProducer = true ∧ s.imported = false ∧ s.takenOver = true ∧ s.goods ≠ .coffee
  deontic := .permission fun s p => ∀ m, s.firstSaleMonth = some m → inTenDaysAfter m p

/-- Rulebook čl. 24 st. 1 c with st. 3: "Korištenjem akciznih proizvoda iz stava (1) tačka c) ovog člana
[za vlastitu potrošnju] smatra se i količina akciznih markica koje nisu vraćene u roku od 180 dana od
dana preuzimanja akciznih markica." Čl. 25 st. 3: "Obračunatu akcizu u slučajevima … korištenja
akciznih proizvoda za vlastitu potrošnju proizvođača, porezni obveznik je dužan platiti u roku od deset
dana po isteku mjeseca u kojem je nastala obaveza obračunavanja akcize." The obligation arises when the
180 days end. No words limit it to stamps not yet put on goods. -/
def payAfter180Days : Norm Stamps Payment where
  source := rulebookSource
  scope s := s.domesticProducer = true ∧ s.takenOver = true ∧ s.returnedIn180Days = false
  exceptions := [destroyedStamps]
  deontic := .duty fun s p => inTenDaysAfter s.month180DaysEnd p

/-- Spirits stamped and kept in the producer's store, sold six months after the 180 days ended. -/
def witness : Stamps where
  goods := .spirits
  domesticProducer := true
  imported := false
  takenOver := true
  returnedIn180Days := false
  destructionProved := false
  month180DaysEnd := 6
  firstSaleMonth := some 12

/-- Witness: a domestic distiller takes over stamps, puts them on bottles that age in its store, and
sells them first in month 12; the 180 days ended in month 6. By the law it may pay on the 10th of month
13; by the rulebook that is late, for the term ended on the 10th of month 7. The goods were not consumed
(law čl. 22 g speaks of 'korištenja akciznih proizvoda'), so the law's own term for own consumption
(čl. 23 st. 5) does not reach them. Spirits are used because čl. 23 st. 3 names tobacco stamps (tač. c)
without the words 'kod uvoza'; the witness does not depend on how that is read. -/
theorem conflict : GenuineConflict payAfterSale payAfter180Days := by
  refine ⟨witness, ⟨⟨by simp [payAfterSale, witness], by simp [payAfterSale]⟩,
    ⟨by simp [payAfter180Days, witness], by simp [payAfter180Days, destroyedStamps, witness]⟩, ?_⟩, ?_⟩
  · refine ⟨⟨13, 10⟩, ?_, ?_⟩
    · intro m hm
      have : m = 12 := by simpa [witness] using hm.symm
      subst this
      exact Or.inr ⟨rfl, Nat.le_refl _⟩
    · simp [inTenDaysAfter, witness]
  · exact unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The same before any sale: the law sets no term yet, the rulebook's has run out. -/
theorem collides_unsold :
    Collide payAfterSale payAfter180Days { witness with firstSaleMonth := none } := by
  refine ⟨⟨by simp [payAfterSale, witness], by simp [payAfterSale]⟩,
    ⟨by simp [payAfter180Days, witness], by simp [payAfter180Days, destroyedStamps, witness]⟩, ?_⟩
  exact ⟨⟨13, 10⟩, by simp, by simp [inTenDaysAfter, witness]⟩

/-- Control: goods first sold no later than the month in which the 180 days end. -/
theorem no_collision_if_sold_in_time (s : Stamps) (m : Nat) (hm : s.firstSaleMonth = some m)
    (hle : m ≤ s.month180DaysEnd) : ¬ Collide payAfterSale payAfter180Days s := by
  intro ⟨_, _, p, hp, hn⟩
  apply hn
  have h := hp m hm
  simp only [inTenDaysAfter] at h ⊢
  omega

end BihLaw.Findings.Bih3219CrossCheck
