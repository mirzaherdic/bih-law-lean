import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-3230: Buyer of a first home who sells it within five years of the VAT refund: keeps the refund (Zakon o PDV čl. 54a st. 1 and 4) vs repays it with interest (Pravilnik o primjeni Zakona o PDV čl. 105a st. 14 and 15)

Zakon o porezu na dodatu vrijednost (BiH; Službeni glasnik BiH 9/05 to 20/25; the Parliamentary Assembly's unofficial
consolidated text) and the Governing Board of the Indirect Taxation Authority's Pravilnik o primjeni Zakona o porezu na
dodatu vrijednost (93/05 to 45/26; 93/05 with the thirteen amending rulebooks applied in `corpus/`). Formalized in MH-2214.
čl. 54a was inserted by 20/25, čl. 105a by 45/26.

Modelling choices.
* Situation: a buyer to whom the refund was approved and who later sells the home. Conduct: the amount the buyer pays back.
* Law čl. 54a st. 1 gives a right to the refund 'prilikom kupovine prvog stambenog objekta': its conditions are those of
  the buyer and the home at the purchase. St. 4 is the law's only ground for collecting the tax afterwards, 'postupanje
  suprotno odredbama ovog člana'. Read together: a buyer who met st. 1 and 2 may keep the refund (pay back nothing), and
  st. 4 is written as an `Exception`. No paragraph of čl. 54a speaks of a later sale, so a sale is not 'contrary to this
  article'. The permission is thus inferred from an unconditional right and the closed ground of st. 4; the law does not
  say in words that the home may be sold.
* Rulebook čl. 105a st. 14 forbids the sale for five years and says it does so 'saglasno odredbi člana 54a. stav (4)'; st.
  15 orders repayment with interest. The clash is proved on st. 15, which presupposes the sale.
* The law's st. 5 has the Governing Board regulate 'bliže … uslovi i način povrata': read, as in BIH-0503, as working out
  the conditions of st. 1 and 2 and the procedure. If 'uslovi' covered a duty to keep the home, nothing would collide.
-/

namespace BihLaw.Findings.Bih3230

open BihLaw BihLaw.Patterns

/-- A refund on a first home and the later sale of the home. Dates are `YYYYMMDD`. -/
structure Case where
  /-- The buyer is an adult natural person, a BiH citizen with permanent residence in BiH (law čl. 54a st. 1). -/
  adultCitizenResident : Bool
  /-- A newly built home in BiH intended for living (law čl. 54a st. 2). -/
  newlyBuiltResidential : Bool
  /-- It was the buyer's first home (law čl. 54a st. 1). -/
  firstHome : Bool
  /-- A later check found conduct contrary to law čl. 54a (st. 4), such as a false certificate. -/
  contraryToArticle : Bool
  /-- The refund approved and paid, in fening. -/
  refund : Nat
  /-- The day the decision approving the refund was served (rulebook čl. 105a st. 14). -/
  servedOn : Nat
  /-- The day the buyer disposed of the home. -/
  soldOn : Nat
  /-- The interest that runs on the amount, in fening (rulebook čl. 105a st. 15). -/
  interest : Nat
  deriving Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 54a st. 4: "Ako se naknadnim provjerama UIO ili organa iz stava 3. ovog člana utvrdi postupanje suprotno
odredbama ovog člana, UIO će naknadno obračunati i naplatiti PDV." -/
def contraryConduct : Exception Case :=
  { source := lawSrc "čl. 54a st. 4"
    holds := fun c => c.contraryToArticle = true }

/-- Law čl. 54a st. 1: "Punoljetno fizičko lice koje je državljanin Bosne i Hercegovine sa stalnim mjestom prebivališta u
Bosni i Hercegovini, koje je kupac stambenog objekta, ima pravo na povrat PDV-a prilikom kupovine prvog stambenog
objekta."

Conditions encoded: the buyer and the home of st. 1 and 2, a refund paid; exception: st. 4. Allowed: paying back nothing. -/
def keepRefund : Norm Case (Qty .fening) :=
  { source := lawSrc "čl. 54a st. 1"
    scope := fun c => c.adultCitizenResident = true ∧ c.newlyBuiltResidential = true ∧ c.firstHome = true ∧ 0 < c.refund
    exceptions := [contraryConduct]
    deontic := .permission fun _ paid => paid = ⟨0⟩ }

/-- Rulebook čl. 105a st. 15: "Ukoliko kupac prvog stana ne postupi po stavu (14) ovog člana Pravilnika, dužan je …
obračunati, prijaviti i jednokratno platiti PDV … u iznosu koji je jednak ukupnom iznosu odobrenog povrata PDV-a uvećanom
za pripadajući iznos kamate …"; st. 14: "lice kojem je odobren povrat PDV-a po osnovu kupovine prvog stana ne može otuđiti
nabavljeni stan prije isteka roka od 5 (pet) godina računajući od dana kada mu je rješenje kojim je odobren povrat
uručeno."

Conditions encoded: a refund approved, and the home disposed of after service of the decision and before five years have
run out (the last day, the same date five years on, is still within them). Compliant: paying the refund with interest. -/
def repayRefund : Norm Case (Qty .fening) :=
  { source := rulebookSrc "čl. 105a st. 14-15"
    scope := fun c => 0 < c.refund ∧ c.servedOn ≤ c.soldOn ∧ c.soldOn ≤ c.servedOn + 50000
    deontic := .duty fun c paid => paid = ⟨c.refund + c.interest⟩ }

/-- Witness: a refund of 9.000 KM served on 15 January 2027, the flat sold on 1 June 2029. -/
def witness : Case :=
  { adultCitizenResident := true, newlyBuiltResidential := true, firstHome := true, contraryToArticle := false,
    refund := 900000, servedOn := 20270115, soldOn := 20290601, interest := 100000 }

theorem collide : Collide repayRefund keepRefund witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, by decide⟩, ⟨⟨rfl, rfl, rfl, by decide⟩, ?_⟩,
    ⟨⟨0⟩, rfl, ?_⟩⟩
  · intro e he hs
    cases he with
    | head => exact Bool.noConfusion hs
    | tail _ h => cases h
  · intro h
    exact absurd (congrArg Qty.val h) (by decide)

/-- The witness in words: an adult BiH citizen resident in BiH truthfully obtains the refund of 9.000 KM of VAT on a first,
newly built flat; the decision is served in January 2027. In June 2029 the buyer sells the flat to move for work. Law
čl. 54a ties the refund to the purchase and has the tax collected later only for conduct contrary to that article, which
says nothing on a sale, so the buyer may keep it. Rulebook čl. 105a st. 15 has the buyer pay the 9.000 KM back with
interest (the amount of interest is assumed; it plays no part). The rulebook is a bylaw of the law and neither yields, so no
reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict repayRefund keepRefund :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: where a check finds conduct contrary to čl. 54a itself, the law too has the tax collected; nothing collides. -/
theorem no_collision_if_contrary (c : Case) (h : c.contraryToArticle = true) : ¬ Collide repayRefund keepRefund c :=
  not_collide_of_defeated_right ⟨contraryConduct, List.mem_singleton.mpr rfl, h⟩

/-- Control: a sale after the five years is outside the rulebook's rule. -/
theorem no_collision_after_five_years (c : Case) (h : c.servedOn + 50000 < c.soldOn) :
    ¬ Collide repayRefund keepRefund c :=
  fun hc => Nat.not_lt.mpr hc.1.1.2.2 h

end BihLaw.Findings.Bih3230
