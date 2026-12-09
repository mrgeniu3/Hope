# Hope 

**Hope** is a modular Terminal User Interface (TUI) client written in Bash for searching and reading Wikipedia directly from your Linux compatibility in mind, Hope brings a clean, interactive menu-driven experience to Wikipedia browsing.

Built for [Hack Club Bashed](https://bashed.hackclub.com/)

---

## Features 

* **Interactive TUI Menus:** Powered by 'dialog' for keyboard-navigable menus, input boxes, and scrollable artical views.
* **Wikipedia Search & Reading:** Query Wikipedia articles via the MediaWiki API and read clean summaries inside the terminal.
* **Modular Architecture:** Separated into configuration, API logic, and UI control for easy maintenance and rapid feature expansion.
* **Custom Styling:** Supports custom terminal color schemes and configurable search limits.
 
---

```text 
  Hope/
   |---config.sh # Application settings, API defaults, and dialog color/theme configs
   |---wiki_api.sh # Wikipedia API requests, JSON parsing, and text formatting logic
   |---main.sh # Entry point, dialog menus, and main program control loop
   |---README.md # Project documentation
```