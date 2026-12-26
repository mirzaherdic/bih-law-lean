import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3219: excise on stamps a domestic producer took more than 180 days ago and has not returned, while nothing has been sold or delivered: not yet payable (Zakon o akcizama u BiH čl. 23 st. 4) vs payable as own consumption (Pravilnik o primjeni Zakona o akcizama u BiH čl. 24 st. 3 with čl. 25 st. 3)

Bosnia and Herzegovina: Zakon o akcizama u Bosni i Hercegovini (Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22;
the Parliamentary Assembly's unofficial consolidation of August 2022) and Pravilnik o primjeni Zakona o akcizama u Bosni
i Hercegovini (50/09 with its eight amending rulebooks). Formalized in MH-2211. Rulebook čl. 24 st. 3 was inserted by
85/22 čl. 3, after the law's last amendment (50/22).

The texts.
* Law čl. 22 tač. d: for spirits, fruit brandy and wine the obligation to **calculate** the excise arises when the stamps are
  taken. Tač. g: for own consumption, 'korištenja akciznih proizvoda od strane proizvođača za vlastitu potrošnju'.
* Law čl. 23 st. 1: the calculated excise is paid within the time limits of the following paragraphs. St. 4: 'U slučajevima iz
  člana 22. stav (1) tač. c) i d) ovog zakona, za proizvode koji ne podliježu plaćanju akcize prema stavu (3) ovog člana
  poreski obveznik dužan je akcizu platiti u roku od deset dana po isteku mjeseca u kojem je došlo do izdavanja računa
  proizvođača pri prvoj prodaji ili u trenutku isporuke proizvoda, ako je isporuka obavljena prije izdavanja računa.' St. 5:
  own consumption is paid within ten days after the month in which the obligation arose.
* Rulebook čl. 24 st. 3: 'Korištenjem akciznih proizvoda iz stava (1) tačka c) ovog člana smatra se i količina akciznih
  markica koje nisu vraćene u roku od 180 dana od dana preuzimanja akciznih markica.' St. 1 tač. c: excise is calculated
  when goods are used for own consumption. Čl. 25 st. 3: it is paid 'u roku od deset dana po isteku mjeseca u kojem je
  nastala obaveza obračunavanja akcize'.
* Stamps rulebook (50/09) čl. 22 st. 2: unused and damaged stamps are to be returned within 180 days of taking them.

Readings the proof rests on.
* **The law's time limit is also the taxpayer's right to wait (`mayWait`).** Čl. 23 st. 4 is worded as a duty. As two
  duties to pay by a day, the paragraphs do not clash: paying early meets both (`early_payment_meets_both`). The conflict
  is that the law ties the payment to an event, the first sale or delivery, and before it asks for nothing, while the
  rulebook makes the same person pay without it. This permission is inferred from 'u roku', no clause states it.
* **'nisu vraćene' (`StampReading`).** Either only stamps that should have been returned, the unused and damaged ones of
  čl. 22 of the stamps rulebook (`returnable`), or every stamp that did not come back, those on bottles too (`all`).
  Taken to the letter, the second would also reach stamps on goods long sold and taxed, so the first is the better one.
  The witness is a roll of unused stamps, which falls under both (`conflict` holds for either reading);
  `collide_on_bottles` adds stamped bottles in the cellar, on the second only.
* **The law's paragraph governs unused stamps.** Its case is 'preuzimanja akciznih markica za … vina', which is complete when
  the stamps are taken; it does not ask that the bottles already exist.
* **The rulebook's fiction does not move the case to law čl. 22 tač. g (`Fiction`).** Tač. g asks for use of excise goods by
  the producer; a stamp in a drawer is not that. The Board may regulate the handling of stamps (law čl. 25 st. 3), not when
  the tax falls due, and it put the fiction in the rulebook of čl. 43, not in the act of čl. 25 st. 3. If the law were read
  as letting the Board say what counts as own consumption, čl. 23 st. 5 would take the case from st. 4 and nothing would
  collide (`no_collision_if_authorised`).

Modelling choices. The situation is looked at on the tenth day after the month in which the 180 days ended. Conduct: whether
the excise on those stamps has been paid by then. Actual own consumption is an exception to st. 4 (law čl. 23 st. 5).
Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih3219

/-- Which stamps rulebook čl. 24 st. 3 means by 'nisu vraćene'. -/
inductive StampReading where
  /-- The unused and damaged ones, which are to be returned. -/
  | returnable
  /-- Every stamp not returned, also one on a bottle. -/
  | all
  deriving Repr, DecidableEq

/-- Whether the law lets the Board say what counts as own consumption (čl. 22 tač. g). -/
inductive Fiction where
  /-- No: tač. g is actual use of goods. -/
  | ownCase
  /-- Yes: what the rulebook deems own consumption is a case of tač. g. -/
  | authorised
  deriving Repr, DecidableEq

/-- Stamps for spirits, fruit brandy or wine, on the tenth day after the month in which 180 days from taking them ended. -/
structure Stamps where
  /-- Taken for goods made in BiH (not imported: law čl. 23 st. 3 does not cover them). -/
  domestic : Bool
  /-- The goods they were taken for were sold or delivered by the end of that month. -/
  soldOrDelivered : Bool
  /-- The producer used the goods for its own consumption. -/
  ownUse : Bool
  /-- Returned (or proved destroyed) within 180 days. -/
  returned : Bool
  /-- Unused or damaged stamps (stamps rulebook čl. 22), not on goods. -/
  unusedOrDamaged : Bool
  deriving Repr

/-- Whether the excise on the stamps has been paid by that day. -/
structure Payment where
  paid : Bool
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 50/09, 80/11, 48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22", article }

/-- The stamps rulebook čl. 24 st. 3 deems used, on reading `r`: not returned within 180 days. -/
def deemedUsed (r : StampReading) (s : Stamps) : Prop :=
  s.returned = false ∧ (r = .returnable → s.unusedOrDamaged = true)

/-- Law čl. 23 st. 5 with čl. 22 tač. g: own consumption has its own time limit. With `Fiction.authorised` it takes in
what the rulebook deems own consumption. -/
def ownConsumption (r : StampReading) (f : Fiction) : Exception Stamps :=
  { source := lawSrc "čl. 23 st. 5, čl. 22 tač. g"
    holds := fun s => s.ownUse = true ∨ (f = .authorised ∧ deemedUsed r s) }

/-- Law čl. 23 st. 4: "U slučajevima iz člana 22. stav (1) tač. c) i d) ovog zakona, za proizvode koji ne podliježu
plaćanju akcize prema stavu (3) ovog člana poreski obveznik dužan je akcizu platiti u roku od deset dana po isteku
mjeseca u kojem je došlo do izdavanja računa proizvođača pri prvoj prodaji ili u trenutku isporuke proizvoda, …".

Conditions encoded: stamps taken for spirits or wine (the situation type) made in BiH, no sale or delivery yet. Exception:
own consumption. Allowed: not having paid. -/
def mayWait (r : StampReading) (f : Fiction) : Norm Stamps Payment :=
  { source := lawSrc "čl. 23 st. 4"
    scope := fun s => s.domestic = true ∧ s.soldOrDelivered = false
    exceptions := [ownConsumption r f]
    deontic := .permission fun _ c => c.paid = false }

/-- Rulebook čl. 24 st. 3 with čl. 24 st. 1 tač. c and čl. 25 st. 3: "Korištenjem akciznih proizvoda iz stava (1) tačka c)
ovog člana smatra se i količina akciznih markica koje nisu vraćene u roku od 180 dana od dana preuzimanja akciznih
markica."; "porezni obveznik je dužan platiti u roku od deset dana po isteku mjeseca u kojem je nastala obaveza
obračunavanja akcize".

Conditions encoded: stamps of a domestic producer (čl. 25 st. 3 'za vlastitu potrošnju proizvođača') not returned within
180 days, on reading `r`. Compliant: the excise has been paid. -/
def payAfter180Days (r : StampReading) : Norm Stamps Payment :=
  { source := rulebookSrc "čl. 24 st. 3, čl. 25 st. 3"
    scope := fun s => s.domestic = true ∧ deemedUsed r s
    deontic := .duty fun _ c => c.paid = true }

/-- A winery's unused stamps after 180 days. -/
def witness : Stamps :=
  { domestic := true, soldOrDelivered := false, ownUse := false, returned := false, unusedOrDamaged := true }

/-- Stamped bottles maturing in the cellar. -/
def bottles : Stamps := { witness with unusedOrDamaged := false }

theorem mayWait_applies {r : StampReading} {s : Stamps} (h : (mayWait r .ownCase).scope s) (hu : s.ownUse = false) :
    (mayWait r .ownCase).applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [mayWait, List.mem_singleton] at he
  subst he
  intro ho
  rcases ho with ho | ⟨hf, _⟩
  · rw [hu] at ho; exact Bool.noConfusion ho
  · exact Fiction.noConfusion hf

theorem collide (r : StampReading) : Collide (mayWait r .ownCase) (payAfter180Days r) witness :=
  ⟨mayWait_applies ⟨rfl, rfl⟩ rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun _ => rfl⟩,
    ⟨⟨false⟩, rfl, fun h => Bool.noConfusion h⟩⟩

theorem unsettled (r : StampReading) (f : Fiction) :
    ¬ Settled (mayWait r f) (payAfter180Days r) ∧ ¬ Settled (payAfter180Days r) (mayWait r f) :=
  unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)

/-- The witness in words: a winery in Herzegovina takes 5.000 stamps on 20 January 2026 for wine it means to bottle. By 19
July, the 180th day, the stamps lie unused in its safe, it has not returned them, and no bottle they were taken for has
been sold or delivered. On 10 August: law čl. 23 st. 4 has the excise on stamps taken for domestic wine paid within ten
days after the month of the first sale or delivery, and there has been none, so the winery need not have paid. Rulebook
čl. 24 st. 3 deems the stamps used for own consumption, so čl. 25 st. 3 has the excise paid by that day. This holds on
either reading of 'nisu vraćene'. The rulebook is a bylaw of the law and neither yields: no reconciling rule decides
(*lex superior* names the law). -/
theorem conflict : GenuineConflict (mayWait .returnable .ownCase) (payAfter180Days .returnable) :=
  ⟨witness, collide .returnable, unsettled .returnable .ownCase⟩

/-- The same on the wide reading of 'nisu vraćene'. -/
theorem conflict_all : GenuineConflict (mayWait .all .ownCase) (payAfter180Days .all) :=
  ⟨witness, collide .all, unsettled .all .ownCase⟩

/-- On the wide reading stamped, unsold bottles in the cellar collide too. -/
theorem collide_on_bottles : Collide (mayWait .all .ownCase) (payAfter180Days .all) bottles :=
  ⟨mayWait_applies ⟨rfl, rfl⟩ rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun h => StampReading.noConfusion h⟩,
    ⟨⟨false⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- On the narrow reading they do not. -/
theorem no_collision_on_bottles : ¬ Collide (mayWait .returnable .ownCase) (payAfter180Days .returnable) bottles :=
  fun hc => Bool.noConfusion (hc.2.1.1.2.2 rfl)

/-- The reading not taken: if what the rulebook deems own consumption were a case of law čl. 22 tač. g, čl. 23 st. 5 would
govern it and nothing would collide. -/
theorem no_collision_if_authorised (r : StampReading) (s : Stamps) :
    ¬ Collide (mayWait r .authorised) (payAfter180Days r) s := by
  intro ⟨ha, hb, _⟩
  exact ha.2 (ownConsumption r .authorised) (List.mem_singleton.mpr rfl) (Or.inr ⟨rfl, hb.1.2⟩)

/-- The law's paragraph as a bare duty: once the goods were sold or delivered, the excise is paid. -/
def lawDuty : Norm Stamps Payment :=
  { source := lawSrc "čl. 23 st. 4"
    scope := fun s => s.domestic = true
    deontic := .duty fun s c => s.soldOrDelivered = true → c.paid = true }

/-- Read only as duties to pay by a day, the two do not clash: whoever pays early meets both. -/
theorem early_payment_meets_both (r : StampReading) (s : Stamps) : ¬ Collide lawDuty (payAfter180Days r) s :=
  fun hc => hc.2.2 ⟨true⟩ ⟨fun _ => rfl, rfl⟩

end BihLaw.Findings.Bih3219
