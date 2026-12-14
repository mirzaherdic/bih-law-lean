import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0060: fine for not adopting and publishing a pravilnik o radu 'u smislu člana 3. stav 4.' (RS Zakon o radu čl. 264 st. 1 tač. 3) vs čl. 3 st. 4, under which that employer may not regulate rights by pravilnik o radu

Zakon o radu of Republika Srpska (Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog
suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26; the corpus's hand
consolidation, MH-256, not an official consolidated text; RS numbers no paragraphs, so 'st. N' is the
N-th paragraph). Formalized in MH-282.

Čl. 264 st. 1 tač. 3 fines an employer 'ako ne donese i ne objavi pravilnik o radu u smislu člana 3.
stav 4.'. Čl. 3 st. 4 speaks of one employer only, the one that refused the representative union's
initiative to negotiate a collective agreement, and forbids it to regulate rights and duties by
pravilnik o radu. Read as written, the penal clause makes that employer liable for not adopting the
very act st. 4 forbids it to adopt: adopting breaks st. 4, not adopting is the offence.

Readings.
* **Literal (formalized).** 'u smislu člana 3. stav 4.' names the employers the offence concerns: those
  st. 4 describes. A penal clause fining an omission is read as a duty
  to do what it fines the employer for not doing (here: adopt and publish a pravilnik o radu).
* **Empty.** A penal clause only punishes a duty written elsewhere; st. 4 contains no duty to adopt a
  pravilnik, so nobody can commit this offence and nothing collides (`no_collision_if_empty`). The
  clause is then a dead reference, a drafting error of another kind; the finding would be rejected.
* What was probably meant (st. 2, when rights are regulated by pravilnik o radu, or st. 6, who adopts
  it) is not formalized: on it the offence concerns other employers. Čl. 3 has not changed since 1/16,
  so the reference is no number left over from an amendment.

Modelling choices.
* Situation: an employer under the act (čl. 2), whether it refused the representative union's
  initiative (st. 4), and whether it is an entrepreneur ('lice koje samostalno obavlja preduzetničku
  djelatnost') with 15 workers or fewer, who adopts no pravilnik o radu under st. 6 ('… ako zapošljava
  više od 15 radnika'). That case is left out of both norms alike (`smallEntrepreneur = false` in both
  scopes), as `docs/method.md` asks for a restriction kept only to stay small: the penal clause is read
  with st. 6's competence rule, and st. 4's prohibition is not modelled for an employer that adopts no
  pravilnik anyway.
* Conduct: whether the employer adopts (and publishes) a pravilnik o radu regulating rights and duties
  from employment ('Pravilnikom o radu … uređuju se prava, obaveze i odgovornosti iz radnog odnosa',
  st. 2).
* Priority: one act, one rank, the same scope, no clause on priority between the two. Čl. 1 st. 1 ('ako
  posebnim zakonima nije drugačije određeno') reserves other laws and is not modelled.
-/

namespace BihLaw.Findings.Bih0060

open BihLaw

/-- An employer under the RS Zakon o radu (čl. 2 st. 1). -/
structure Employer where
  /-- 'Poslodavac koji ne prihvati inicijativu reprezentativnog sindikata za pristupanje pregovorima
  za zaključenje kolektivnog ugovora' (čl. 3 st. 4). -/
  refusedUnionInitiative : Bool
  /-- An entrepreneur employing 15 workers or fewer (outside čl. 3 st. 6). -/
  smallEntrepreneur : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o radu",
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26",
    article }

/-- Čl. 264 st. 1: "Novačnom kaznom u iznosu od 2.000 KM do 12.000 KM kazniće se za prekršaj
poslodavac: … 3) ako ne donese i ne objavi pravilnik o radu u smislu člana 3. stav 4. ovog zakona,"
(the corpus prints 'Novačnom', as published). Čl. 3 st. 6: "Pravilnik o radu donosi nadležni organ
poslodavca određen statutom, odnosno drugim internim aktom i lice koje samostalno obavlja preduzetničku
djelatnost, ako zapošljava više od 15 radnika."

Literal reading. Conditions: the employer described in čl. 3 st. 4 (refused the representative
union's initiative), one that adopts a pravilnik under st. 6. Compliant: it adopts and publishes a
pravilnik o radu. -/
def adoptOrBeFined : Norm Employer Bool :=
  { source := src "čl. 264 st. 1 tač. 3"
    scope := fun e => e.refusedUnionInitiative = true ∧ e.smallEntrepreneur = false
    deontic := .duty fun _ adopts => adopts = true }

/-- Čl. 3 st. 4: "Poslodavac koji ne prihvati inicijativu reprezentativnog sindikata za pristupanje
pregovorima za zaključenje kolektivnog ugovora, ne može Pravilnikom o radu da uredi prava i obaveze iz
radnog odnosa."

Conditions: the employer refused the representative union's initiative (the small-entrepreneur case
left out, as in the other norm). Compliant: it does not regulate rights and duties by pravilnik o
radu. -/
def noPravilnik : Norm Employer Bool :=
  { source := src "čl. 3 st. 4"
    scope := fun e => e.refusedUnionInitiative = true ∧ e.smallEntrepreneur = false
    deontic := .duty fun _ adopts => adopts = false }

/-- Witness: a company with 40 workers whose representative union proposed negotiations on a collective
agreement, which the employer refused. -/
def witness : Employer := { refusedUnionInitiative := true, smallEntrepreneur := false }

theorem collide : Collide adoptOrBeFined noPravilnik witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun c h => by
      have h₁ : c = true := h.1
      have h₂ : c = false := h.2
      rw [h₁] at h₂
      cases h₂⟩

/-- The witness in words: a company with 40 workers refuses its representative union's initiative to
negotiate a collective agreement. Čl. 3 st. 4 forbids it to regulate rights and duties by pravilnik o
radu; čl. 264 st. 1 tač. 3, read as written, fines it for not adopting and publishing a pravilnik o
radu 'u smislu člana 3. stav 4.'. No conduct escapes both. Two provisions of one act with the same
conditions and no clause on priority: no rule settles it. -/
theorem conflict : GenuineConflict adoptOrBeFined noPravilnik :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The empty reading: the penal clause punishes only a duty to adopt that čl. 3 st. 4 contains, and
it contains none, so the offence has no case. -/
def adoptOrBeFinedEmpty : Norm Employer Bool :=
  { adoptOrBeFined with scope := fun _ => False }

theorem no_collision_if_empty (e : Employer) : ¬ Collide adoptOrBeFinedEmpty noPravilnik e :=
  fun h => h.1.1

end BihLaw.Findings.Bih0060
