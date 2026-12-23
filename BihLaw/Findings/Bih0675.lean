import BihLaw.Defects

/-!
# BIH-0675: the offence of a health institution that "ускраћује лицима права из члана 19. овог закона", an article that states a principle and gives no right

Tuzlanski kanton, Закон о здравственој заштити Тузланског кантона (Službene novine Tuzlanskog kantona 12/25, 2/26; 2/26
applied in `corpus/`, no official consolidated text), čl. 211 st. 1 tač. 1: "Новчаном казном од 10.000,00 КМ до 15.000,00
КМ биће кажњена за прекршај здравствена установа ако: 1) ускраћује лицима права из члана 19. овог закона;". St. 2 fines the
responsible person for the same offence. Formalized in MH-738.

* Čl. 19, whole: "Начело специјализованог приступа обезбјеђује се организовањем и развијањем посебних специјализованих
  клиничких, јавно-здравствених достигнућа и знања, те њиховом примјеном у пракси." It is one of the principles of
  division III (čl. 14–21) and says how the health system secures it. It names no holder and no entitlement.
* Čl. 23 st. 2: "Сваком пацијенту из става (1) овог члана гарантују се права на: а) … т) …", nineteen rights.

**The reading.** The offence is read with the article it names, as in BIH-0578 and BIH-0625. The intended article is plain:
the federal law's čl. 225 st. 1 tač. 1 cites its article on patients' rights (čl. 27), which is čl. 23 here, and the item on
private practitioners (čl. 215 st. 1 tač. 1) cites čl. 23. But a penal item is not extended to conduct it does not name.
`repaired_live` shows that with čl. 23 the item has cases.

Modelling choices.
* An article is given by its statements (`content`): a principle of the system, or a right guaranteed to a person.
  'права из члана N.' are the rights article N guarantees.
* A situation is a denial of a patients' right by someone: who denies, and which right of čl. 23 st. 2 it is. Conduct: whether the
  offender is fined.
-/

namespace BihLaw.Findings.Bih0675

open BihLaw

/-- The rights of čl. 23 st. 2, items а) to т). -/
inductive Right where
  | access | information | participation | freeChoice | consent | confidentiality | dataSecrecy | dignity
  | reliefOfPain | respectForTime | insightIntoRecords | leavingInstitution | researchSubject | prevention
  | complaint | damages | diet | personalContacts | religiousRites
  deriving DecidableEq

/-- What a sentence of an article states. -/
inductive Statement where
  /-- how the health system secures a principle, with no holder of a right -/
  | principle
  /-- a right guaranteed to a person -/
  | guarantees (r : Right)

/-- The articles tač. 1 could cite. -/
inductive Article where
  /-- the principle of the specialised approach, the article tač. 1 cites -/
  | art19
  /-- the rights of patients, as a control -/
  | art23
  deriving DecidableEq

/-- Whether the article makes the statement. -/
def Article.states : Article → Statement → Prop
  | .art19, .principle => True
  | .art19, .guarantees _ => False
  | .art23, .guarantees _ => True
  | .art23, .principle => False

/-- Someone denies a person a right. -/
structure Denial where
  /-- "здравствена установа" -/
  byInstitution : Bool
  right : Right

def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о здравственој заштити Тузланског кантона",
    gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26", article }

/-- čl. 211 st. 1 tač. 1 (quoted above), with the article it cites as a parameter: `offence .art19` is the rule as
written.

Conditions encoded: the actor is a health institution ("здравствена установа"); it denies persons a right ("ускраћује лицима
права"; every situation is a denial); the right is one of the cited article ("из члана 19. овог закона"). No exception is written
elsewhere. Conduct: whether the institution is fined ("биће кажњена"). -/
def offence (ref : Article) : Norm Denial Bool :=
  { source := src "čl. 211 st. 1 tač. 1",
    enacted := 20250821,
    scope := fun s => s.byInstitution = true ∧ ref.states (.guarantees s.right),
    deontic := .duty fun _ fined => fined = true }

/-- Čl. 19 guarantees no right, so no denial is one of 'права из члана 19.' and tač. 1 has no case. -/
theorem defect : DeadRule (offence .art19) := by
  intro _ ⟨_, h⟩
  exact h

/-- Control: read with čl. 23, the rule is live: a hospital that denies a patient insight into the medical records. -/
theorem repaired_live : ¬ DeadRule (offence .art23) :=
  not_deadRule_of_scope (s := ⟨true, .insightIntoRecords⟩) ⟨rfl, trivial⟩

end BihLaw.Findings.Bih0675
