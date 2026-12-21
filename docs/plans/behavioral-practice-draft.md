# Behavioral Interview · черновик общей практики

Все истории вымышлены. Не выдавай их за свой опыт. Сначала ответь вслух без подсказки, затем сравни структуру и запиши собственную версию. Для историй используй STAR (Situation, Task, Action, Result). Для гипотетических ситуаций назови уточняющий вопрос, варианты, решение и способ проверить результат.

## Знакомство и мотивация

1. **Tell me about yourself.** I’m a backend developer. I build tools for libraries. I enjoy talking to librarians and turning daily problems into simple features. Now I’d like to work on a product used by more teams.
2. **Why this role and this company?** I tried your reading app. I liked how easy it was to save books offline. I want to work on the part that keeps reading lists in sync across devices.
3. **What are you looking for next?** I’d like to own a feature from the first user interview to the first release. I also want regular feedback on my design decisions.
4. **What do you know about our product and team?** Your app helps readers share book lists. The job description mentions a small team that owns the API. How does that team work with mobile engineers?

## Истории из опыта

5. **What project are you proud of?** Readers often lost their place when they switched devices. I owned the bookmark API. I added a preview when two bookmarks conflicted. In our next user test, readers could choose the right page without help.
6. **What difficult technical problem did you solve?** An offline device could overwrite a newer bookmark. I reproduced it with two phones and added a version check. Now the app asks the reader before replacing a newer value.
7. **What process did you improve?** Bug reports often missed the device type. I added a short form and tried it with support. The next reports had enough detail to reproduce the issue.
8. **Tell me about a difficult decision.** We could merge bookmarks automatically or ask readers to choose. I chose to ask because people sometimes go back to an earlier chapter on purpose. It added a step, but readers kept control.
9. **How did you handle competing deadlines?** A school needed an export while we were working on new search filters. I checked both deadlines and found that the school had a fixed event. We shipped the export first and agreed on a new date for filters.
10. **How did you get people to agree?** Support wanted more fields in the bug form. Design wanted fewer. I showed both teams three recent reports. We agreed to make only the fields needed to reproduce a bug mandatory.
11. **Tell me about a mistake.** I assumed every book had one author. My export left out co-authors. I corrected the file, told the librarian and added a test with two authors. Now I ask for unusual examples before I build an export.
12. **How did you respond to difficult feedback?** A colleague said my reviews were hard to follow. I asked for an example. I started marking which comments needed a change and which were suggestions. She said it was easier to decide what to do next.
13. **How did you lead a project?** I led a small catalogue update. I split the work by user task and set up a shared demo each Friday. We spotted a missing permissions check during the first demo and fixed it before launch.
14. **How did you help a teammate grow?** A teammate wanted to run a demo. We practised together and I asked questions as a reader. She ran the next demo herself and collected feedback from the librarians.
15. **How did you deal with uncertainty?** We didn’t know what teachers meant by a shared list. I drew two versions and asked a teacher to walk me through a lesson. We learned that students only needed to read the list, so we left editing out.

## Ожидания

16. **Why should we hire you?** I connect backend decisions to user needs. For example, I checked how readers used bookmarks before choosing how to handle conflicts. I’d bring that habit to your sync team.
17. **Where do you work best?** I work best when goals are clear and people can question a plan. A short written decision helps me stay focused.
18. **How do you handle pressure?** I list what can go wrong, pick the most urgent issue and agree on the next update. That gives me time to focus and keeps others informed.
19. **What would you do in your first 30, 60 and 90 days?** In month one I’d learn the product and ship a small fix. By day 60 I’d own a small feature. By day 90 I’d review its impact with the team and agree on what to improve.

## Ситуации

20. **The deadline is close and details are missing. What do you do?** I’d ask what must work on day one. I’d write down my assumptions, build the smallest useful version and show it early. If the risk was still high, I’d ask the owner to choose what to cut.
21. **What if requirements change just before release?** I’d ask why the change matters now. I’d compare delaying the release with shipping the change later. I’d confirm the decision with the owner and update the test plan.
22. **What if you disagree with your manager’s design?** I’d ask which constraint matters most. If we disagreed about speed, I’d suggest a small test. I’d share the results, agree on a decision and set a date to review it.
23. **What if a teammate is falling behind?** I’d talk to them privately and ask what’s blocking them. I’d offer to pair on one part. We’d agree on a checkpoint and tell the team about any delivery risk without sharing personal details.

## Вторая попытка

Возьми одну историю из 5–15. Ответь на другой вопрос той же историей, меняя акцент. Например, для 6 объясни причину ошибки, для 8 — цену выбранного решения. Проверь, понятно ли, что сделал лично ты и откуда знаешь результат.

- Уточнения интервьюера — What did you personally do? What else did you consider? How did you know it worked?
- Опоры для ответа — I was responsible for … / The trade-off was … / I checked this by … / Next time I would …
- Вопросы команде — How do you measure success after six months? What is the hardest problem right now? Who makes design decisions? How do engineers get feedback? What can I learn here?
