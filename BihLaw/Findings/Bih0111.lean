import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0111: a failing bank in Republika Srpska: the Agency must open restructuring when its conditions are met (ZB RS čl. 231 st. 1) vs it must open compulsory liquidation, with withdrawal of the licence, when the bank cannot continue and bankruptcy conditions are not met (ZB RS čl. 265 st. 1 tač. 2, st. 4)

Zakon o bankama Republike Srpske (Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25;
the text in `corpus/` has the amendments applied). Formalized in MH-332.

The law. Restructuring: 'Agencija donosi odluku o pokretanju postupka restrukturiranja banke kada utvrdi
da su ispunjeni slјedeći uslovi: 1) da je stanje banke takvo da ona ne može ili vjerovatno neće moći
nastaviti sa poslovanjem, 2) da nije razumno očekivati da bi bilo koja druga mjera … mogla u razumnom roku
otkloniti smetnje za nastavak poslovanja banke …, 3) da je restrukturiranje banke u javnom interesu'
(čl. 231 st. 1). 'Smatra se da je stanje banke takvo da ona ne može ili vjerovatno neće moći nastaviti sa
poslovanjem u smislu ovog zakona, ako je ispunjen najmanje jedan od slјedećih uslova: … 3) banka je
nelikvidna …, osim ako joj je za te namjene već odobrena kratkoročna javna finansijska podrška' (st. 3).
Compulsory liquidation: 'Agencija pokreće postupak prinudne likvidacije banke u slјedećim slučajevima:
1) ako usvoji izvještaj privremenog upravnika …, 2) ako banka ne može ili vjerovatno neće moći nastaviti
poslovanje, a nisu ispunjeni uslovi za otvaranje stečajnog postupka i 3) ako nisu ispunjeni uslovi za
sprovođenje dobrovolјne likvidacije' (čl. 265 st. 1); 'Istovremeno sa pokretanjem postupka prinudne
likvidacije i imenovanjem likvidacionog upravnika Agencija donosi i rješenje o oduzimanju dozvole za rad
banke' (st. 4); 'Danom imenovanja likvidacionog upravnika prestaju sva ovlašćenja, nadležnosti i prava
organa upravlјanja i akcionara banke' (st. 5). Bankruptcy grounds: čl. 272 st. 2 tač. 1–3.

Why the two openings exclude each other. The law treats restructuring and liquidation as alternatives:
restructuring is in the public interest when its goals 'ne bi mogli ostvariti u istoj mjeri sprovođenjem
likvidacionog ili stečajnog postupka nad bankom' (čl. 231 st. 4); a bank in restructuring keeps its licence
until the transfer has met the goals or they cannot be met (čl. 30 st. 1 tač. 4–5), and its organs' powers
pass to a special administrator (čl. 239 st. 4), whereas liquidation withdraws the licence at once and
hands every power to a liquidator (čl. 265 st. 4–6). The law carves restructuring out of other mandatory
measures (čl. 30 st. 1 tač. 7 'osim u slučaju donošenja odluke o restrukturiranju banke'; čl. 272 st. 2
'ako nisu ispunjeni uslovi za restrukturiranje banke'), but not out of čl. 265.

Modelling choices.
* Situation: a bank in RS; whether it is illiquid and whether short-term public support was already
  granted for that (čl. 231 st. 3 tač. 3); whether another failure ground of st. 3 holds (tač. 1, 2, 4);
  the bankruptcy grounds of čl. 272 st. 2 (account blocked, insolvency, capital shortfall); whether the
  conditions for voluntary liquidation are met (čl. 260); whether the bank performs critical functions
  (čl. 222; used only to tell the comparison situations apart).
* Open terms: 'nije razumno očekivati …' and 'javni interes' (čl. 231 st. 1 tač. 2–3, st. 4), 'objektivne
  okolnosti … u kratkom periodu biti nesolventna' (čl. 272 st. 2 tač. 2) and 'procijeni da neće biti
  sposobna da ispunjava svoje dospjele novčane obaveze' (tač. 3): the Agency determines them.
* The list of čl. 265 st. 1 ends with 'i', as the lists of alternatives in čl. 30 st. 1 and čl. 265 st. 2
  do. The liquidation norm encodes tač. 2 together with tač. 3 (no voluntary liquidation), so the witness
  falls under it whether tač. 3 is an alternative or a condition of tač. 2. Read as all three cumulative
  (tač. 1 too), the duty would arise only after a provisional administrator's report proposing liquidation;
  the alternatives lists of the same law speak against that reading.
* 'uslovi za otvaranje stečajnog postupka' (čl. 265 st. 1 tač. 2) are read as the grounds of čl. 272 st. 2
  tač. 1–3. Read to include the clause 'ako nisu ispunjeni uslovi za restrukturiranje banke', they would
  never be met where restructuring is due, which only widens the overlap. The tail of čl. 272 st. 2
  tač. 3 ('a nisu ispunjeni uslovi za likvidaciju') is left out of that ground: it only narrows a ground the
  witness already fails (no capital shortfall), and keeping it would make the liquidation norm refer to
  itself.
* Conduct: which procedure the Agency opens: restructuring, compulsory liquidation or neither (they exclude
  each other, above).
* Priority: one act, one legal order and rank; the scopes cross (restructuring also needs the open terms of
  čl. 231 st. 1 tač. 2–3, liquidation the absence of bankruptcy grounds and of voluntary liquidation); no
  clause on priority between them: `unsettled_within_act_of_incomparable`.

Cross-check (MH-333, `BihLaw.Findings.Bih0111CrossCheck`). The remark above that the reading of 'uslovi za
otvaranje stečajnog postupka' with čl. 272 st. 2's clause 'ako nisu ispunjeni uslovi za restrukturiranje
banke' "only widens the overlap" misses its effect: under it the restructuring duty lies inside the
liquidation duty, and if tač. 3 of čl. 265 st. 1 holds for every licensed bank (the Agency's consent to a
voluntary liquidation ends the licence, čl. 260 st. 5, 7), *lex specialis* settles the collision
(`Bih0111CrossCheck.settled`). The conflict proved here rests on reading 'uslovi' as the grounds only, or
the conditions of voluntary liquidation as the general meeting's decision and sufficient funds without the
consent (`voluntaryBank`); the finding stays a candidate.
-/

namespace BihLaw.Findings.Bih0111

/-- A bank with its seat in Republika Srpska, as the Agency finds it. -/
structure Case where
  /-- The bank is illiquid (čl. 231 st. 3 tač. 3). -/
  illiquid : Bool
  /-- Short-term public financial support has already been granted to it for that purpose (čl. 231 st. 3
  tač. 3, 'osim ako'). -/
  shortTermPublicSupport : Bool
  /-- Another failure ground of čl. 231 st. 3 holds (tač. 1, 2 or 4). -/
  otherFailureGround : Bool
  /-- The bank's account has been blocked on a creditor's order for more than two working days (čl. 272 st. 2
  tač. 1). -/
  accountBlocked : Bool
  /-- The value of the bank's liabilities exceeds that of its assets (čl. 272 st. 2 tač. 2, st. 4). -/
  insolvent : Bool
  /-- Despite supervisory measures the bank does not meet the capital requirements (čl. 272 st. 2 tač. 3). -/
  capitalShortfall : Bool
  /-- The conditions for voluntary liquidation are met: a decision of the general meeting while the bank has
  enough funds to cover all its obligations (čl. 260 st. 1–2), with the Agency's consent (st. 5). -/
  voluntaryLiquidationConditions : Bool
  /-- The bank performs critical functions (čl. 222). Not a condition of either norm. -/
  criticalFunctions : Bool
  deriving Repr

/-- Conduct: the procedure the Agency opens. Restructuring and compulsory liquidation exclude each other
(module comment). -/
inductive Opening where
  | restructuring
  | compulsoryLiquidation
  | neither
  deriving Repr, DecidableEq

def zbSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25", article }

/-- Čl. 231 st. 1 tač. 2. -/
def noAlternative : OpenTerm Case :=
  { term := "nije razumno očekivati da bi bilo koja druga mjera banke ili lica iz privatnog sektora ili mjere nadzora, uklјučujući i mjere rane intervencije, ili mjere otpisa ili konverzije instrumenata kapitala i prihvatljivih obaveza, mogle u razumnom roku otkloniti smetnje za nastavak poslovanja banke"
    source := zbSource "čl. 231 st. 1 tač. 2"
    decidedBy := "Agencija za bankarstvo Republike Srpske"
    why := "a forecast 'uzimajući u obzir sve okolnosti pojedinačnog slučaja'; the law gives no criteria" }

/-- Čl. 231 st. 1 tač. 3, st. 4. -/
def publicInterest : OpenTerm Case :=
  { term := "da je restrukturiranje banke u javnom interesu"
    source := zbSource "čl. 231 st. 1 tač. 3, st. 4"
    decidedBy := "Agencija za bankarstvo Republike Srpske"
    why := "st. 4 ties it to financial stability and to goals not achievable to the same extent by liquidation or bankruptcy: an assessment" }

/-- Čl. 272 st. 2 tač. 2, second branch. -/
def imminentInsolvency : OpenTerm Case :=
  { term := "postoje objektivne okolnosti na osnovu kojih se utvrđuje da će u kratkom periodu biti nesolventna"
    source := zbSource "čl. 272 st. 2 tač. 2"
    decidedBy := "Agencija za bankarstvo Republike Srpske"
    why := "a forecast; 'kratak period' is not defined" }

/-- Čl. 272 st. 2 tač. 3. -/
def unableToPay : OpenTerm Case :=
  { term := "ako procijeni da neće biti sposobna da ispunjava svoje dospjele novčane obaveze"
    source := zbSource "čl. 272 st. 2 tač. 3"
    decidedBy := "Agencija za bankarstvo Republike Srpske"
    why := "the Agency's assessment of future solvency" }

/-- Čl. 231 st. 3: the bank cannot or likely will not be able to continue 'u smislu ovog zakona' (so also
for čl. 265 st. 1 tač. 2). Tač. 3 is spelled out; tač. 1, 2 and 4 are `otherFailureGround`. -/
def cannotContinue (s : Case) : Prop :=
  (s.illiquid = true ∧ s.shortTermPublicSupport = false) ∨ s.otherFailureGround = true

/-- The grounds for opening bankruptcy, čl. 272 st. 2 tač. 1–3 (see the module comment for the tail of
tač. 3). -/
def bankruptcyGround (s : Case) : Prop :=
  s.accountBlocked = true ∨ s.insolvent = true ∨ imminentInsolvency.Holds s ∨
    (s.capitalShortfall = true ∧ unableToPay.Holds s)

/-- Čl. 231 st. 1: "Agencija donosi odluku o pokretanju postupka restrukturiranja banke kada utvrdi da su
ispunjeni slјedeći uslovi: 1) da je stanje banke takvo da ona ne može ili vjerovatno neće moći nastaviti sa
poslovanjem, 2) da nije razumno očekivati da bi bilo koja druga mjera … mogla u razumnom roku otkloniti
smetnje za nastavak poslovanja banke …, 3) da je restrukturiranje banke u javnom interesu."

Conditions encoded: tač. 1 (with st. 3), tač. 2 and 3 as open terms. Compliant: opening restructuring. -/
def restructure : Norm Case Opening :=
  { source := zbSource "čl. 231 st. 1"
    scope := fun s => cannotContinue s ∧ noAlternative.Holds s ∧ publicInterest.Holds s
    deontic := .duty fun _ c => c = .restructuring }

/-- Čl. 265 st. 1 tač. 2 and 3, st. 4: "Agencija pokreće postupak prinudne likvidacije banke u slјedećim
slučajevima: … 2) ako banka ne može ili vjerovatno neće moći nastaviti poslovanje, a nisu ispunjeni uslovi za
otvaranje stečajnog postupka i 3) ako nisu ispunjeni uslovi za sprovođenje dobrovolјne likvidacije";
"Istovremeno sa pokretanjem postupka prinudne likvidacije … Agencija donosi i rješenje o oduzimanju dozvole
za rad banke."

Conditions encoded: the bank cannot continue (čl. 231 st. 3), no bankruptcy ground (čl. 272 st. 2), the
conditions for voluntary liquidation not met. Compliant: opening compulsory liquidation. -/
def liquidate : Norm Case Opening :=
  { source := zbSource "čl. 265 st. 1 tač. 2–3, st. 4"
    scope := fun s => cannotContinue s ∧ ¬ bankruptcyGround s ∧ s.voluntaryLiquidationConditions = false
    deontic := .duty fun _ c => c = .compulsoryLiquidation }

/-- An illiquid but solvent bank with critical functions, account not blocked, capital requirements met, no
public support, no voluntary liquidation. -/
def witness : Case :=
  { illiquid := true, shortTermPublicSupport := false, otherFailureGround := false, accountBlocked := false,
    insolvent := false, capitalShortfall := false, voluntaryLiquidationConditions := false,
    criticalFunctions := true }

/-- The same bank without critical functions (for the comparison of scopes). -/
def smallBank : Case := { witness with criticalFunctions := false }

/-- The same bank whose general meeting has resolved on voluntary liquidation, with funds for all its
obligations and the Agency's consent (for the comparison of scopes). -/
def voluntaryBank : Case := { witness with voluntaryLiquidationConditions := true }

theorem restructure_applies {s : Case} (hc : cannotContinue s)
    (h : Determined [noAlternative, publicInterest] s) : restructure.applies s :=
  Norm.applies_of_no_exceptions rfl
    ⟨hc, h noAlternative (List.Mem.head _), h publicInterest (List.Mem.tail _ (List.Mem.head _))⟩

theorem witness_cannotContinue : cannotContinue witness := Or.inl ⟨rfl, rfl⟩

theorem liquidate_applies (hb : ¬ imminentInsolvency.Holds witness) : liquidate.applies witness := by
  refine Norm.applies_of_no_exceptions rfl ⟨witness_cannotContinue, ?_, rfl⟩
  intro h
  rcases h with h | h | h | ⟨h, _⟩
  · exact Bool.false_ne_true h
  · exact Bool.false_ne_true h
  · exact hb h
  · exact Bool.false_ne_true h

theorem collide (h : Determined [noAlternative, publicInterest] witness)
    (hb : ¬ imminentInsolvency.Holds witness) : Collide restructure liquidate witness :=
  ⟨restructure_applies witness_cannotContinue h, liquidate_applies hb,
    fun c ⟨h1, h2⟩ => by
      have e : Opening.restructuring = Opening.compulsoryLiquidation := h1.symm.trans h2
      cases e⟩

/-- The scopes cross: restructuring covers a bank whose shareholders could liquidate it voluntarily (if the
Agency finds the open terms met there), liquidation covers a bank whose restructuring the Agency finds not in
the public interest. -/
theorem incomparable (hv : Determined [noAlternative, publicInterest] voluntaryBank)
    (hs : ¬ publicInterest.Holds smallBank) (hsb : ¬ imminentInsolvency.Holds smallBank) :
    ¬ MoreSpecific restructure liquidate ∧ ¬ MoreSpecific liquidate restructure :=
  ⟨not_moreSpecific_of (t := voluntaryBank) (restructure_applies (Or.inl ⟨rfl, rfl⟩) hv).1
      (fun h => Bool.noConfusion h.2.2),
    not_moreSpecific_of (t := smallBank)
      ⟨Or.inl ⟨rfl, rfl⟩, fun h => by
        rcases h with h | h | h | ⟨h, _⟩
        · exact Bool.false_ne_true h
        · exact Bool.false_ne_true h
        · exact hsb h
        · exact Bool.false_ne_true h, rfl⟩
      (fun h => hs h.2.2)⟩

/-- The witness in words: a bank in Republika Srpska that performs critical functions becomes illiquid; it is
solvent, its account is not blocked, it meets its capital requirements, it has received no short-term public
support, and its shareholders have not resolved on voluntary liquidation. The Agency finds that no other
measure would remove the obstacles in a reasonable time and that restructuring is in the public interest, and
that there are no objective circumstances showing it will soon be insolvent. Čl. 231 st. 1 obliges the Agency
to open restructuring; čl. 265 st. 1 tač. 2 (with tač. 3) obliges it to open compulsory liquidation and, with
it, to withdraw the licence (st. 4). The two procedures exclude each other, and no provision of the law says
which prevails: the conflict is genuine if the Agency determines the open terms so (the hypotheses), also at
the two comparison situations that show the scopes cross. -/
theorem conflict (h : Determined [noAlternative, publicInterest] witness)
    (hb : ¬ imminentInsolvency.Holds witness)
    (hv : Determined [noAlternative, publicInterest] voluntaryBank)
    (hs : ¬ publicInterest.Holds smallBank) (hsb : ¬ imminentInsolvency.Holds smallBank) :
    GenuineConflict restructure liquidate :=
  ⟨witness, collide h hb,
    unsettled_within_act_of_incomparable rfl (incomparable hv hs hsb).1 (incomparable hv hs hsb).2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0111
