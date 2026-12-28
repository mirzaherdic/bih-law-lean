import BihLaw.Defeasible

/-!
# BIH-2271, blind cross-check (MH-2096)

Independent second formalization, from the claim and the corpus text only. The economic unit of a prison sells goods on the market at a profit.
The law on the execution of criminal sanctions (1998) says that these units pay no profit tax and that the computed tax goes to a Fund kept by the
Ministry. The profit tax law (2016) makes federal institutions taxpayers for the profit of their market activity and names no exemption for prisons.

An exemption from a tax says something only where that tax would be due. So both norms are written for the same case, 'tax is due on the profit of a
market activity' (`TaxDue`), and differ in whose profit it is. The control `settled_if_compared_whole` shows what follows without that.
-/

namespace BihLaw.Findings.Bih2271CrossCheck

/-- The FBiH law on the execution of criminal sanctions, at the article given. -/
def sanctionsLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24"
    article }

/-- The FBiH profit tax law, at the article given. -/
def profitTaxLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o porezu na dobit"
    gazette := "Službene novine Federacije BiH 15/16, 15/20"
    article }

/-- Who makes the profit. A prison is a legal person and a 'posebna federalna ustanova' (sanctions law čl. 119 st. 1 to 3), not an administrative
body: the rules on such bodies apply to its organization and way of work only (čl. 119 st. 4). -/
inductive Person where
  /-- 'kaznenopopravni zavod' -/
  | prison
  /-- 'odgojno-popravni zavod', to which the rules on economic units apply accordingly (sanctions law čl. 216) -/
  | reformatory
  /-- any other legal person of profit tax law čl. 4 st. 1 tač. c -/
  | otherListed
  /-- anyone else -/
  | other
  deriving DecidableEq

/-- One tax period of one person, after its profit tax return. Amounts in fening. -/
structure Situation where
  person : Person
  /-- 'registrirana u skladu sa posebnim propisima' (profit tax law čl. 4 st. 2) -/
  registered : Bool
  /-- it carries on a market activity and has income from the market other than that of čl. 4 st. 1 tač. c -/
  market : Bool
  /-- the profit is that of the person's economic unit ('privredna jedinica') -/
  ofEconomicUnit : Bool
  /-- the activity is a service the prison runs itself for its own needs (sanctions law čl. 166 st. 1) -/
  forOwnNeeds : Bool
  /-- profit tax on that profit, computed and shown in the return -/
  tax : Nat
  /-- advances already paid -/
  advances : Nat

/-- What is paid after the return. -/
structure Conduct where
  /-- to the public revenue, as profit tax -/
  toRevenue : Nat
  /-- working days between the return and that payment -/
  workingDays : Nat
  /-- to the Fund for the development of the institutions (sanctions law čl. 163 st. 1) -/
  toFund : Nat

/-- The tax law's conditions apart from the kind of person: a registered person has profit from a market activity, and the return shows more tax than
the advances paid. -/
def TaxDue (s : Situation) : Prop :=
  s.registered = true ∧ s.market = true ∧ s.advances < s.tax

/-- Sanctions law čl. 162 st. 1 tač. 1: 'Privredne jedinice kaznenopopravnih zavoda ne plaćaju: 1) porez na dobit preduzeća'; čl. 163 st. 1: 'Privredna
jedinica dužna je obračunavati porez na dobit iz stava 1. člana 162. ovog zakona i uplatiti u Fond za razvoj ustanova'. The unit may leave the
public revenue unpaid and pays the computed tax to the Fund. Čl. 166 st. 1 takes out services for the prison's own needs. Both articles are of
44/98 (23 November 1998, in force on the eighth day, čl. 239); no amendment touched them. -/
def exemption : Norm Situation Conduct where
  source := sanctionsLaw "čl. 162 st. 1 tač. 1; čl. 163 st. 1"
  enacted := 19981201
  scope s := (s.person = .prison ∨ s.person = .reformatory) ∧ s.ofEconomicUnit = true ∧ TaxDue s
  exceptions := [{ source := sanctionsLaw "čl. 166 st. 1", holds := fun s => s.forOwnNeeds = true }]
  deontic := .permission fun s c => c.toRevenue = 0 ∧ c.toFund = s.tax

/-- Profit tax law čl. 4 st. 2: 'Ako pravna lica iz stava (1) tačka c) ovog člana, koja su registrirana u skladu sa posebnim propisima, obavljaju neku tržišnu
djelatnost te ostvaruju i druge prihode sa tržišta, izuzev prihoda navedenih u stavu (1) tačka c) ovog člana, obveznici su poreza na dobit za dobit koju
ostvare obavljanjem takvih djelatnosti'; tač. c names 'federalne, kantonalne i lokalne ustanove, zavodi'. Čl. 53 st. 2: 'Ako je porez koji je utvrđen i
iskazan u prijavi poreza na dobit veći od iznosa ranije uplaćenih akontacija poreza na dobit, obveznik je tu razliku dužan uplatiti najkasnije 20
radnih dana nakon dana podnošenja porezne prijave.' The law has no clause for exemptions of other laws. Of 15/16, in force on
the eighth day after its publication (čl. 62); 15/20 did not touch these articles. -/
def taxDuty : Norm Situation Conduct where
  source := profitTaxLaw "čl. 4 st. 2; čl. 53 st. 2"
  enacted := 20160305
  scope s := s.person ≠ .other ∧ TaxDue s
  deontic := .duty fun s c => c.toRevenue = s.tax - s.advances ∧ c.workingDays ≤ 20

/-- A prison whose economic unit sells furniture on the market; the return shows 10.000 KM of tax and no advance was paid. -/
def witness : Situation :=
  { person := .prison, registered := true, market := true, ofEconomicUnit := true, forOwnNeeds := false, tax := 1000000, advances := 0 }

theorem exemption_applies : exemption.applies witness := by
  refine ⟨⟨Or.inl rfl, rfl, rfl, rfl, by decide⟩, ?_⟩
  intro e he
  simp [exemption] at he
  subst he
  simp [witness]

theorem taxDuty_applies : taxDuty.applies witness :=
  ⟨⟨by decide, rfl, rfl, by decide⟩, by simp [taxDuty]⟩

/-- The exemption is the special rule: every case of it is a case of the duty, and the duty also covers other institutions. -/
theorem exemption_special : PrevailsBy .specialis exemption taxDuty := by
  refine ⟨rfl, rfl, ?_, { witness with person := .otherListed }, ⟨by decide, rfl, rfl, by decide⟩, ?_⟩
  · intro t h
    refine ⟨?_, h.2.2⟩
    intro e
    rcases h.1 with h | h <;> rw [e] at h <;> cases h
  · intro h
    rcases h.1 with h | h <;> cases h

/-- The profit tax law is the later act. -/
theorem taxDuty_later : PrevailsBy .posterior taxDuty exemption :=
  ⟨rfl, rfl, by simp [taxDuty, exemption, profitTaxLaw, sanctionsLaw], by simp [exemption], by simp [taxDuty, exemption]⟩

/-- **The conflict.** In the witness the sanctions law lets the tax stay unpaid to the public revenue (the 10.000 KM go to the Fund); the profit tax law
orders the same sum to be paid as profit tax within 20 working days. The earlier law is the special one and the later law the general one, and
neither has a clause on the other. -/
theorem conflict : GenuineConflict exemption taxDuty := by
  refine ⟨witness, ⟨exemption_applies, taxDuty_applies, ⟨0, 0, 1000000⟩, ⟨rfl, rfl⟩, ?_⟩,
    unsettled_specialis_posterior exemption_special taxDuty_later⟩
  intro h
  exact absurd h.1 (by decide)

/-! ## Controls: the readings the result turns on -/

/-- Čl. 163 st. 1 alone, as a duty to pay the computed sum to the Fund. -/
def fundDuty : Norm Situation Conduct :=
  { exemption with
    source := sanctionsLaw "čl. 163 st. 1"
    deontic := .duty fun s c => c.toFund = s.tax }

/-- The duty to pay the Fund does not collide with the tax: both sums can be paid. The conflict comes from čl. 162. -/
theorem fund_alone_no_collision (s : Situation) : ¬ Collide fundDuty taxDuty s :=
  fun h => h.2.2 ⟨s.tax - s.advances, 0, s.tax⟩ ⟨rfl, rfl, Nat.zero_le 20⟩

/-- The exemption written also for units on whose profit no tax is due. -/
def exemptionWhole : Norm Situation Conduct :=
  { exemption with scope := fun s => (s.person = .prison ∨ s.person = .reformatory) ∧ s.ofEconomicUnit = true }

/-- **On that comparison the later law prevails**: the conditions cross. Not the reading taken: where no tax is due there is nothing to be exempt
from, so such cases do not make the exemption a wider rule. -/
theorem settled_if_compared_whole : Settled taxDuty exemptionWhole := by
  refine ⟨⟨.posterior, rfl, taxDuty_later⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    exact absurd (h.2.2.1 { witness with market := false } ⟨Or.inl rfl, rfl⟩).2.2.1 (by decide)
  | posterior => exact absurd h.2.2.2.2 (by simp [taxDuty, exemptionWhole, exemption])
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by simp [taxDuty, exemptionWhole, exemption, profitTaxLaw, sanctionsLaw, Rank.Above])
    · exact absurd h.1 (by simp [exemptionWhole, exemption, sanctionsLaw])
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2271CrossCheck
