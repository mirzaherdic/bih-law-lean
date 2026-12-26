import BihLaw.Defeasible

/-!
# BIH-3129: release of a citizen with unsettled employment or family obligations: excluded (Zakon o državljanstvu RS čl. 20 tač. v, g) vs not among the conditions unless a final decision sets the debt (Zakon o državljanstvu BiH čl. 21 tač. c)

Formalized in MH-2165. RS law 59/14; state law in the official consolidated text 22/16.

* RS law čl. 20: 'Državljaninu Republike Srpske koji živi na teritoriji Republike Srpske može biti odobren otpust iz državljanstva Republike Srpske na osnovu zahtjeva za otpust, uz
  odgovarajuće priložene dokumente kojima dokazuje: a) [age], b) da je izmirio sve doprinose, poreze i druge zakonske obaveze prema fizičkim i pravnim licima za
  koje postoji izvršna isprava, v) da je izmirio obaveze iz socijalnog osiguranja i radnog odnosa, g) da je izmirio imovinsko-pravne obaveze iz bračnih i roditeljskih odnosa prema licima
  koja imaju prebivalište na teritoriji Republike Srpske', d) [no criminal bar] and đ) [another citizenship].
* State law čl. 21: 'Otpust iz državljanstva BiH može biti odobren na osnovu zahtjeva lica koje živi na teritoriji Bosne i Hercegovine, koje ispunjava slijedeće uslove: … c) da je izmirio sve nužne doprinose, poreze ili druge zakonske obaveze
  plaćanja utvrđene pravosnažnim odlukama nadležnih organa'; a, b, d as in the RS law; e) military obligations.

**An obligation without a decision.** Tač. v and g name no instrument, while tač. b of the same article does ('za koje postoji izvršna isprava'), so they reach obligations nobody has
yet ruled on. Such obligations exist: a parent who does not live with the child owes maintenance by law (RS Porodični zakon čl. 91, 99 st. 5), before a court sets the amount. Read as
meaning only what a final decision has set, tač. v and g ask for nothing the state law does not (`apart_if_final_decision`); that reading is **not** taken, as it leaves them
nothing beside tač. b.

**The RS law refuses.** Release is one of the ways citizenship ends (čl. 19) and čl. 20 opens it to one who proves all of its points; one who does not is refused (čl. 32 st. 1).
He cannot renounce, as he does not live abroad (RS law čl. 23 st. 1, state law čl. 19 st. 1).

**'Može biti odobren'** gives no right to release. The clash is between what the state law lets the entity's authority grant and what the RS law forbids it to grant. If the state list is
read only as the least that must be met, to which an entity law may add, nothing collides (`apart_if_minimum`). That is **not** taken: the state law names the conditions
('slijedeće uslove') and leaves the entity the decision in the single case, not the making of further conditions; so also in the twin BIH-2328.

**No statelessness.** State law čl. 17 is carried as an exception; the witness already has another citizenship.

**Priority.** Two legal orders, and neither provision gives way to the other in its words. State law čl. 1 st. 2 (entity laws 'moraju biti u skladu sa … ovim
zakonom') names the law to follow; it does not settle a clash across legal orders.

Conduct: whether the release is granted.
-/

namespace BihLaw.Findings.Bih3129

open BihLaw

/-- A citizen of Republika Srpska who asks for release. -/
structure Applicant where
  /-- lives in the territory of Republika Srpska, so also in BiH -/
  livesInRs : Bool
  adult : Bool
  /-- the criminal condition of both laws is met (the difference is BIH-3130) -/
  noCriminalBar : Bool
  /-- contributions and taxes are paid -/
  contributionsAndTaxesPaid : Bool
  /-- every debt with an enforceable instrument is paid (RS tač. b), final decisions included -/
  enforceableDebtsPaid : Bool
  /-- obligations of social insurance and employment are settled, whether or not anyone has ruled on them (RS tač. v) -/
  employmentObligationsSettled : Bool
  /-- property obligations of marriage and parenthood towards residents of Republika Srpska are settled, whether or not anyone has ruled on them (RS tač. g) -/
  familyObligationsSettled : Bool
  /-- already has another citizenship -/
  holdsForeign : Bool
  guaranteedForeign : Bool
  /-- state law čl. 21 tač. e -/
  militaryObligationsFulfilled : Bool
  deriving Repr

def rsLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

/-- What both laws ask: age, no criminal bar, contributions, taxes and debts set by a final decision paid, another citizenship. -/
def Common (a : Applicant) : Prop :=
  a.adult = true ∧ a.noCriminalBar = true ∧ a.contributionsAndTaxesPaid = true ∧ a.enforceableDebtsPaid = true ∧
    (a.holdsForeign = true ∨ a.guaranteedForeign = true)

/-- State law čl. 21 (quoted above). Conditions encoded: lives in BiH (here: in Republika Srpska); tač. a to e. Of tač. c the model asks for every enforceable debt, more than the
state law's final decisions, so that the case does not turn on that difference. Exception: čl. 17. -/
def state : Norm Applicant Bool :=
  { source := stateLaw "čl. 21 tač. c"
    scope := fun a => a.livesInRs = true ∧ Common a ∧ a.militaryObligationsFulfilled = true
    exceptions := [{ source := stateLaw "čl. 17", holds := fun a => a.holdsForeign = false }]
    deontic := .permission fun _ granted => granted = true }

/-- RS law čl. 20 (quoted above), `settled` for tač. v and g. Scope: every request for release by a citizen of Republika Srpska. Compliant: granted only to one who lives there and meets
every point. -/
def rsWith (settled : Applicant → Prop) : Norm Applicant Bool :=
  { source := rsLaw "čl. 20 tač. v, g"
    scope := fun _ => True
    deontic := .duty fun a granted => granted = true → a.livesInRs = true ∧ Common a ∧ settled a }

/-- As written: the obligations are settled, with or without a decision. -/
def rs : Norm Applicant Bool := rsWith fun a => a.employmentObligationsSettled = true ∧ a.familyObligationsSettled = true

/-- Lives in Banja Luka, has German citizenship and meets every condition of the state law; `work` and `family` say whether those obligations are settled. -/
def applicant (work family : Bool) : Applicant := ⟨true, true, true, true, true, work, family, true, false, true⟩

theorem collide {work family : Bool} (h : ¬ (work = true ∧ family = true)) : Collide state rs (applicant work family) :=
  ⟨⟨⟨rfl, ⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩, rfl⟩, fun e he hh => by
      cases he with
      | head => exact Bool.noConfusion hh
      | tail _ h' => cases h'⟩, Norm.applies_of_no_exceptions rfl trivial, true, rfl, fun hc => h (hc rfl).2.2⟩

/-- Witness: a man who owes maintenance for his child in Prijedor, which no court has yet set. The state law lets his release be granted; the RS law has it refused. -/
theorem conflict : GenuineConflict state rs :=
  ⟨applicant true false, collide (fun h => Bool.noConfusion h.2), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for an unsettled obligation to a former employer (tač. v alone). -/
theorem conflict_employment : GenuineConflictAt state rs (applicant false true) :=
  ⟨collide (fun h => Bool.noConfusion h.1), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: once both are settled the laws agree. -/
theorem apart_if_settled (a : Applicant) (h : a.employmentObligationsSettled = true ∧ a.familyObligationsSettled = true) : ¬ Collide state rs a :=
  fun ⟨hs, _, _, _, hn⟩ => hn fun _ => ⟨hs.1.1, hs.1.2.1, h⟩

/-- Tač. v and g read as the debts an enforceable decision has set (**not** taken). -/
theorem apart_if_final_decision (a : Applicant) : ¬ Collide state (rsWith fun a => a.enforceableDebtsPaid = true) a :=
  fun ⟨hs, _, _, _, hn⟩ => hn fun _ => ⟨hs.1.1, hs.1.2.1, hs.1.2.1.2.2.2.1⟩

/-- The state list read as the least that must be met (**not** taken): a limit on granting, and no permission. -/
def stateMinimum : Norm Applicant Bool :=
  { source := stateLaw "čl. 21"
    scope := fun a => a.livesInRs = true
    deontic := .duty fun a granted => granted = true → Common a ∧ a.militaryObligationsFulfilled = true ∧ a.holdsForeign = true }

theorem apart_if_minimum (a : Applicant) : ¬ Collide stateMinimum rs a :=
  fun ⟨_, _, hc⟩ => hc false ⟨fun h => Bool.noConfusion h, fun h => Bool.noConfusion h⟩

end BihLaw.Findings.Bih3129
