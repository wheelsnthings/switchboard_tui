# Example Web App Plan

## Goal

Create a small, self-contained web app that can be used for UI and workflow testing without any package installation or backend services.

## Decisions

- Use plain HTML, CSS, and JavaScript so the project runs by opening `src/index.html`.
- Model the app as a request dashboard to cover filtering, creation, deletion, and state transitions.
- Persist state with `localStorage` so repeated manual testing sessions can verify retained UI state.

## Scope

- Summary cards with computed counts
- Search and filter controls
- Request creation form
- Request status cycling
- Removal flow
- Recent activity log
