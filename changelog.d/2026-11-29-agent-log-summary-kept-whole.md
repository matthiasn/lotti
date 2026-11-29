### Fixed
- **Agents on long-running projects and tasks could lose their older
  history.** An agent keeps one running summary of everything older than its
  recent entries. On a busy project that summary could come back cut short or
  nearly empty and was kept anyway, so decisions made earlier dropped out of
  what the agent knew; on Mistral Large 4 it often could not be written at
  all. A summary that comes back cut or collapsed is now set aside and
  written again later, and the agent has more room to write it.
