import BihLaw.Defeasible

/-!
# BIH-2271: profit of an economic unit of a prison from the market: no profit tax is paid on it (FBiH Zakon o izvršenju krivičnih sankcija čl. 162 st. 1 tač. 1, čl. 163 st. 1) vs the institution owes it (FBiH Zakon o porezu na dobit čl. 4 st. 2, čl. 53 st. 2)

Formalized in MH-1696. Two laws of the Federation:

Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine (ZIKS; Službene novine Federacije BiH 44/98 with 42/99, 12/09, 42/11 and
39/24; čl. 162 and 163 are the text of 44/98, published 23. 11. 1998, in force on the eighth day after, čl. 239: 1. 12. 1998):
* čl. 162 st. 1: 'Privredne jedinice kaznenopopravnih zavoda ne plaćaju: 1) porez na dobit preduzeća, …'
* čl. 163 st. 1: 'Privredna jedinica dužna je obračunavati porez na dobit iz stava 1. člana 162. ovog zakona i uplatiti u Fond za razvoj ustanova
  … koji se vodi na posebnom računu Federalnog ministarstva.'

Zakon o porezu na dobit (ZPD; 15/16, 15/20; the provisions used are the text of 15/16, published 26. 2. 2016, in force on the eighth day after,
čl. 62: 5. 3. 2016):
* čl. 4 st. 1: not subject to the tax are b) 'organi državne, federalne i kantonalne uprave i lokalne samouprave', c) 'federalne, kantonalne i
  lokalne ustanove, zavodi, …' with revenue from budgets, donations and the like. St. 2: 'Ako pravna lica iz stava (1) tačka c) ovog člana, koja su
  registrirana u skladu sa posebnim propisima, obavljaju neku tržišnu djelatnost te ostvaruju i druge prihode sa tržišta, …, obveznici su poreza na
  dobit za dobit koju ostvare obavljanjem takvih djelatnosti.'
* čl. 3 st. 1: 'Obveznik poreza na dobit je privredno društvo i drugo pravno lice rezident Federacije koji privrednu djelatnost obavlja samostalno i
  trajno … radi ostvarivanja dobiti.'
* čl. 53 st. 2: 'Ako je porez koji je utvrđen i iskazan u prijavi poreza na dobit veći od iznosa ranije uplaćenih akontacija poreza na dobit,
  obveznik je tu razliku dužan uplatiti najkasnije 20 radnih dana nakon dana podnošenja porezne prijave.'

**1. The taxpayer.** The prison: it is the legal person (ZIKS čl. 119 st. 3) and a 'posebna federalna ustanova' (st. 1); the unit exists 'u
kaznenopopravnim zavodima' (čl. 157). ZPD čl. 4 st. 2 reaches it. The unit has marks of a person of its own in the wide sense of ZPD čl. 2 st. 2
tač. c (entry in the court register, čl. 158 st. 2; own debts, loans and accounts, čl. 159, 161, 165); if it is one, and works to make a profit, ZPD
čl. 3 st. 1 reaches it. The result is the same (`conflict`, `conflict_if_unit_is_taxpayer`). The exemption is of the unit's profit, whoever is
taxed for it: if the taxpayer is the prison, čl. 162 and 163 would otherwise free from the tax, and make compute it, one who never owed it. On the narrow
reading nothing collides in the prison's case (`no_collision_if_exemption_is_of_the_unit_alone`).

**2. 'Porez na dobit preduzeća' is today's 'porez na dobit'.** ZIKS čl. 163 st. 1 itself calls it 'porez na dobit iz stava 1. člana 162'. The Zakon o
pripadnosti javnih prihoda (22/06 to 17/22) čl. 4 tač. b still allots the tax in force as 'porez na dobit preduzeća, banaka i drugih finansijskih
organizacija …', and the rulebook on payment applies that point to the tax of 15/16 (čl. 3.1, tač. 3.1.1, 3.1.5).

**3. Priority.** One legal order, one rank, no clause in either law about the other; ZPD čl. 61 ends only the profit tax law of 2007. The exemption is
the special rule and the earlier one, the tax law the general and the later: the rules point opposite ways (`unsettled`).

**What specialis rests on.** Freeing someone from a tax has a subject only where the tax would be due, and čl. 163 has it computed there. So the
exemption is compared on the cases in which profit tax is due, and those of the units are strictly fewer. Read as a rule about units whether or not
any tax is due, it is not strictly narrower, and the later law would prevail (`settled_if_compared_whole`).

**The payment into the Fund does not pay the tax.** Čl. 162 calls it not paying. By the Zakon o Poreznoj upravi a tax is owed 'budžetu' (čl. 3,
tač. 1) and paid 'na propisane račune' (čl. 36 st. 6); it is allotted to a cantonal budget (Zakon o pripadnosti javnih prihoda čl. 10 tač. a). If ZIKS
čl. 163 only told where this tax goes, as the 'poseban zakon' of ZPD čl. 1 st. 2, both laws could be followed (`no_collision_if_fund_counts`).

**The prison is not an 'organ uprave'** (ZPD čl. 4 st. 1 tač. b): the rules on federal administrative bodies apply to it only 'o pitanjima organizacije
i načina rada' (ZIKS čl. 119 st. 4), and the Zakon o organizaciji organa uprave čl. 147 lists it among other bodies to which it applies 'shodno'. If it were
one, it would owe nothing (`no_collision_if_administrative_body`).

Modelling choices. A situation is the return of one legal person resident in the Federation for one tax period, about the profit of one activity. Money
is in fening. The revenue ZPD čl. 4 st. 1 tač. c leaves untaxed is outside `market`.
-/

namespace BihLaw.Findings.Bih2271

open BihLaw

/-- Whose profit it is. -/
inductive Earner where
  /-- the prison, through its economic unit -/
  | prisonByUnit
  /-- the economic unit, if it is a legal person of its own in the sense of ZPD čl. 2 st. 2 tač. c -/
  | unitItself
  /-- the prison, otherwise than through the unit (ZIKS čl. 166) -/
  | prisonOther
  /-- another institution or person of ZPD čl. 4 st. 1 tač. c -/
  | institution
  /-- a company or another legal person of ZPD čl. 3 st. 1 -/
  | company
  /-- a body of ZPD čl. 4 st. 1 tač. b -/
  | administrativeBody
  deriving DecidableEq, Repr

/-- The profit is that of an economic unit of a prison. -/
def Earner.ofUnit : Earner → Prop
  | .prisonByUnit | .unitItself => True
  | _ => False

/-- The profit of one activity in one tax period. -/
structure Return where
  earner : Earner
  /-- it comes from an activity on the market -/
  market : Bool
  /-- the activity is carried on independently, permanently and to make a profit (ZPD čl. 3 st. 1) -/
  forProfit : Bool
  /-- the profit tax computed on it, in fening -/
  tax : Nat
  /-- the advances paid before, in fening -/
  advances : Nat
  deriving Repr

/-- The earner is a taxpayer for this profit: ZPD čl. 4 st. 2 for institutions, čl. 3 st. 1 for others, čl. 4 st. 1 tač. b for bodies. -/
def Return.taxable (r : Return) : Prop :=
  match r.earner with
  | .prisonByUnit | .prisonOther | .institution => r.market = true
  | .unitItself | .company => r.market = true ∧ r.forProfit = true
  | .administrativeBody => False

/-- Profit tax remains to be paid (ZPD čl. 53 st. 2). -/
def Return.due (r : Return) : Prop := r.taxable ∧ r.advances < r.tax

/-- What is paid within the 20 working days, in fening. -/
structure Payment where
  /-- to the budget, on the account for profit tax -/
  budget : Nat
  /-- into the Fund of ZIKS čl. 163 -/
  fund : Nat
  deriving Repr

def ziksSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24", article }

def zpdSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

/-- ZIKS čl. 162 st. 1 tač. 1 with čl. 163 st. 1 (quoted above). Conditions encoded: the profit is that of an economic unit of a prison; profit tax
would be due on it. Allowed: nothing is paid to the budget, the computed tax goes into the Fund. -/
def exemption : Norm Return Payment :=
  { source := ziksSrc "čl. 162 st. 1 tač. 1, čl. 163 st. 1"
    enacted := 19981201
    scope := fun r => r.earner.ofUnit ∧ r.due
    deontic := .permission fun r p => p.budget = 0 ∧ p.fund = r.tax }

/-- ZPD čl. 4 st. 2 (čl. 3 st. 1) with čl. 53 st. 2 (quoted above). Conditions encoded: a taxpayer for this profit; the tax in the return is more than the
advances. Compliant: at least the difference is paid to the budget. -/
def taxDuty : Norm Return Payment :=
  { source := zpdSrc "čl. 4 st. 2, čl. 53 st. 2"
    enacted := 20160305
    scope := Return.due
    deontic := .duty fun r p => r.tax - r.advances ≤ p.budget }

/-- A furniture maker's return: tax of 1.000 KM, no advances. -/
def shop : Return := { earner := .company, market := true, forProfit := true, tax := 100000, advances := 0 }

/-- The exemption governs strictly fewer of the cases in which profit tax is due. -/
theorem more_specific : MoreSpecific exemption taxDuty :=
  ⟨fun _ h => h.2, shop, ⟨⟨rfl, rfl⟩, by decide⟩, fun h => h.1⟩

/-- *Lex specialis* points to the exemption and *lex posterior* to the tax law. -/
theorem unsettled : ¬ Settled exemption taxDuty ∧ ¬ Settled taxDuty exemption :=
  unsettled_specialis_posterior ⟨rfl, rfl, more_specific⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- Wherever tax remains due on the profit of a unit, the two collide. -/
theorem collide_of_due (r : Return) (hu : r.earner.ofUnit) (hd : r.due) : Collide exemption taxDuty r :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hu, hd⟩, Norm.applies_of_no_exceptions rfl hd,
    { budget := 0, fund := r.tax }, ⟨rfl, rfl⟩,
    fun h => Nat.not_le_of_lt (Nat.sub_pos_of_lt hd.2) h⟩

/-- The furniture workshop of a prison sells to shops. The prison is the taxpayer; the tax is 1.000 KM, no advances. -/
def witness : Return := { shop with earner := .prisonByUnit }

/-- The witness in words: the furniture workshop of a prison sells to shops and ends the year with a profit on which the tax is 1.000 KM. The law on
the execution of sanctions lets the 1.000 KM go into the Ministry's Fund and nothing to the budget; the profit tax law, under which an institution owes the tax on what
it earns on the market, wants them paid to the budget within 20 working days. The special law is the earlier one, so no rule decides. -/
theorem conflict : GenuineConflict exemption taxDuty :=
  ⟨witness, collide_of_due witness trivial ⟨rfl, by decide⟩, unsettled⟩

/-- The same where the unit is itself the taxpayer (ZPD čl. 2 st. 2 tač. c, čl. 3 st. 1). -/
theorem conflict_if_unit_is_taxpayer : GenuineConflictAt exemption taxDuty { shop with earner := .unitItself } :=
  ⟨collide_of_due _ trivial ⟨⟨rfl, rfl⟩, by decide⟩, unsettled⟩

/-! ## Readings not taken, and controls -/

/-- The exemption as a rule about every unit, whether or not any tax is due. -/
def exemptionWhole : Norm Return Payment :=
  { exemption with scope := fun r => r.earner.ofUnit }

/-- Compared whole, the exemption also covers units that owe nothing, is not strictly narrower, and gives way to the later law. -/
theorem settled_if_compared_whole : Settled taxDuty exemptionWhole := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Bool.noConfusion (hp.2.2.1 { witness with market := false } trivial).1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold Rank.Above; decide)
    · cases h
    · exact h

/-- The exemption as one of the unit only when the unit is itself the taxpayer. -/
def exemptionOfUnitAlone : Norm Return Payment :=
  { exemption with scope := fun r => r.earner = .unitItself ∧ r.due }

theorem no_collision_if_exemption_is_of_the_unit_alone (r : Return) (h : r.earner = .prisonByUnit) :
    ¬ Collide exemptionOfUnitAlone taxDuty r :=
  fun ⟨ha, _, _⟩ => Earner.noConfusion (h.symm.trans ha.1.1)

/-- The tax duty as met also by a payment into the Fund. -/
def taxDutyAnyAccount : Norm Return Payment :=
  { taxDuty with deontic := .duty fun r p => r.tax - r.advances ≤ p.budget + p.fund }

theorem no_collision_if_fund_counts (r : Return) : ¬ Collide exemption taxDutyAnyAccount r := by
  intro ⟨_, _, p, ⟨_, hf⟩, hn⟩
  apply hn
  show r.tax - r.advances ≤ p.budget + p.fund
  omega

/-- The tax duty if a prison is an 'organ uprave' of ZPD čl. 4 st. 1 tač. b. -/
def taxDutyPrisonIsBody : Norm Return Payment :=
  { taxDuty with scope := fun r => r.due ∧ r.earner ≠ .prisonByUnit ∧ r.earner ≠ .prisonOther }

theorem no_collision_if_administrative_body (r : Return) (h : r.earner = .prisonByUnit) :
    ¬ Collide exemption taxDutyPrisonIsBody r :=
  fun ⟨_, hb, _⟩ => hb.1.2.1 h

/-- Control: what the prison earns otherwise than through its unit is not exempt. -/
theorem apart_outside_unit (r : Return) (h : ¬ r.earner.ofUnit) : ¬ Collide exemption taxDuty r :=
  fun ⟨ha, _, _⟩ => h ha.1.1

end BihLaw.Findings.Bih2271
