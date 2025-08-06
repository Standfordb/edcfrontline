### **Product Requirements Document: EDC FrontLine**

**1. Introduction**
This document outlines the requirements for the "EDC FrontLine" application, a digital tool designed for dance studio owners and artistic directors. The primary purpose of this product is to streamline the complex process of planning a full dance season, from initial choreography assignments to final roster management. It will replace manual, error-prone methods (like spreadsheets or paper) with a centralized, clear, and efficient system.

**2. Problem Statement**
The head of a dance studio faces a significant logistical challenge when planning a new season. They must track numerous interconnected variables, and the lack of a dedicated tool leads to several pain points:
*   **Lack of Central Visibility:** It's difficult to see a high-level overview of all planned dances, their styles, and their statuses.
*   **Complex Roster Management:** Assigning dancers is challenging. It's hard to track who has been assigned to which dances, how many dances each person is in, and, crucially, who has been missed entirely.
*   **Risk of Unbalanced Workloads:** It's easy to accidentally overload some dancers with too many routines while leaving others underutilized.
*   **Manual Data Tracking:** Key metrics for each dance (style, song, length, dancer count, average age) are tracked manually, which is time-consuming and prone to error.
*   **Inefficient Reporting:** Answering simple questions like "How many trios do we have?" or "What is the average age of the dancers in the new contemporary piece?" requires manual counting and calculation.

**3. Goals & Objectives**
*   **Goal:** To dramatically simplify and speed up the season planning process.
    *   **Objective:** Provide a central dashboard to create, view, and manage all dances for the season.
*   **Goal:** To ensure fair and transparent dancer allocation.
    *   **Objective:** Clearly display each dancer's total number of routines and highlight unassigned dancers.
*   **Goal:** To provide instant access to key metrics.
    *   **Objective:** Automatically calculate and display statistics for individual dances (e.g., number of dancers, average age) and for the season as a whole (e.g., total number of solos, duos, groups).

**4. User Personas**
*   **Primary:** **The Studio Head / Artistic Director:** Responsible for all season planning, choreography assignments, and dancer rostering. They are the main user of this tool.
*   **Secondary:** **The Choreographer:** Needs to see which dances they are assigned to, with which dancers, and the specified style/song.

**5. Requirements & Features**

**5.1. The Dashboard / Main View**
*   The dashboard will always display the data for a single, currently active season.
*   Must provide a clear control (e.g., a dropdown menu) to switch between seasons.
*   Must provide an at-a-glance summary of the active season.
*   Must display key statistics for the active season:
    *   Total Number of Dances
    *   Breakdown by dance size: # Solos, # Duos, # Trios, # Small Groups, # Large Groups, # Lines (these categories will be determined automatically by the number of dancers assigned based on Studio Configuration).
*   Must contain a searchable and filterable list of all created dances within the active season. All individual characteristics of a dance (e.g., style, choreographer, song, number of dancers) should be searchable and filterable.

**5.2. Studio Configuration**
*   Users must be able to input and manage studio-specific information.
*   Users must be able to define and adjust the numerical ranges for dance size categories:
    *   Small Group (e.g., 4-8 dancers)
    *   Large Group (e.g., 9-15 dancers)
    *   Line (e.g., 16+ dancers)
    *   These ranges will be used by the system to automatically categorize dances based on the number of assigned dancers.

**5.3. Choreographer Management**
*   Users must be able to **Create, Edit, and Delete** choreographer profiles.
*   Each choreographer profile must contain:
    *   **Name**
    *   Other relevant contact information (e.g., email, phone - *future consideration, not required for initial MVP*).

**5.4. Dance Management**
*   Users must be able to **Create, Edit, and Delete** a dance.
*   Each dance entry must have the following fields:
    *   **Dance Title** (e.g., "Senior Contemporary 2")
    *   **Choreographer** (Assigned from the managed list of choreographers)
    *   **Dance Style** (e.g., Ballet, Tap, Jazz, Hip Hop, Contemporary, Lyrical)
    *   **Song Title**
    *   **Song Length**
*   **Dancer Assignment:**
    *   Users must be able to assign one or more dancers to a dance from a master list of all students.
    *   The system will automatically update the **"Number of Dancers"** field.
    *   The system will automatically categorize the dance (Solo, Duo, etc.) based on the number of dancers and the user-defined group size ranges.
    *   The system will automatically calculate and display the **"Average Age"** of the dancers in the routine, based on their age at the start of the *next calendar year*.

**5.5. Dancer Management**
*   Users must be able to **Create, Edit, and Delete** dancer profiles.
*   Each dancer profile must contain:
    *   **Name**
    *   **Date of Birth** (full date of birth to allow for accurate age calculation for future seasons)
    *   **School Grade** (e.g., 1st Grade, 8th Grade, Senior)
*   The system must provide a master view of all dancers.
*   For each dancer, this view must clearly show:
    *   **Number of assigned dances.**
    *   A list of the specific dances they are in.
*   The system must have a dedicated view or filter to instantly show all **"Unassigned Dancers."**

**5.6. Data Export**
*   Users must be able to export all season data to a single, printable PDF document.
*   The exported PDF should be professionally formatted and easy to read.
*   The document should contain, by default:
    *   A main summary page with the high-level statistics (Total Dances, breakdown by size).
    *   A detailed section for each dance, listing its title, choreographer, style, song, and assigned dancers.
    *   A master roster view, showing each dancer in the studio and a list of the routines they are assigned to.
    *   A list of all unassigned dancers.
*   The studio head must have the option to customize the content of the PDF export, selecting specific sections or details to include or exclude.

**5.7. Season Management**
*   The app must be organized by "Seasons."
*   Users must be able to create a new season, giving it a unique name (e.g., "2025-2026 Season").
*   When creating a new season, the app must offer the option to import the complete dancer list from a previous season to avoid manual re-entry. Dancers who were marked as 'Senior' in the previous season should be automatically omitted from this import, with an option for the user to include them if desired.
*   All dances, assignments, and related data must be scoped to a specific season.
*   Past seasons should be accessible as read-only archives, preserving historical data. Users should also have the option to reactivate a past season, making it the current active season.

**5.8. Sharing & Collaboration**
*   Users must be able to share information directly from the app using the device's native sharing capabilities (e.g., Email, Messages, AirDrop, etc.).
*   The sharing feature must allow the user to select what content to send:
    *   A summary of the full season.
    *   The detailed view of a single dance or a selection of multiple dances.
    *   The full routine list for a specific dancer.
    *   The full routine list for a specific choreographer.
*   The output should be a clean, readable text format suitable for messaging.
*   By default, all available information for the selected content should be included, but the studio head must have the option to remove specific details (e.g., hide dancer names, hide song titles) before sharing.
*   The user can choose one or more recipients using the standard iOS/Android/Desktop share sheet.

**6. Metrics & Success Criteria**
*   **Success:** The tool is used to plan 100% of the upcoming season's dances.
*   **Metric:** All active dancers are accounted for (i.e., the "Unassigned Dancers" list is empty or intentionally contains only non-participating students).
*   **Metric:** The time required to create a full season plan is reduced by at least 50% compared to the previous manual method.

**7. Out of Scope (Future Considerations)**
*   Costume management and assignments.
*   Music file uploads and management.
*   Competition and convention scheduling.
*   Parent/dancer view-only portal.
*   Class scheduling and registration.

**8. Technical Implementation**
*   **Framework:** Flutter - A cross-platform UI toolkit from Google that allows for a single codebase to be deployed on iOS, Android, Windows, macOS, Linux, and the Web. This enables a consistent user experience across all target devices.
*   **Backend & Database:** Firebase - A Backend-as-a-Service (BaaS) platform from Google. We will use Firestore for our real-time database, which will store and sync all dancer, dance, and choreographer data instantly across all of the user's devices. Firebase will also be used for user authentication.

### **9. Aesthetics & User Interface (UI) Design**
The application's visual design should be modern, sleek, and minimalist, prioritizing clarity and ease of use.

*   **Overall Theme:** Modern, sleek, and minimalist.
*   **Color Palette:**
    *   Primary Accent Color: Indigo (used for key interactive elements, highlights, and subtle undertones).
    *   Neutral Colors: A carefully selected palette of grays, whites, and blacks to support the minimalist aesthetic.
*   **Modes:**
    *   **Dark Mode (Default):** The primary visual experience, featuring a dark background with light text and indigo accents.
    *   **Light Mode:** An alternative theme with a light background, dark text, and indigo accents, selectable by the user.
*   **Buttons:** Buttons should be visually distinct and "pop" to clearly indicate interactivity. This can be achieved through subtle shadows, gradients, or a more saturated indigo color.
*   **Typography:** Clean, modern, and highly readable fonts should be used throughout the application.
*   **Iconography:** Simple, clear, and intuitive icons that align with the minimalist aesthetic.
*   **Interactivity:** Where applicable and intuitive (e.g., assigning dancers to dances, reordering lists), the application should leverage drag-and-drop functionality to enhance usability and reduce manual data entry.

### **10. Data Model / Database Schema**
The application will utilize Firebase Firestore as its NoSQL database. Data will be organized into the following collections:

**10.1. `seasons` Collection**
*   Represents individual dance seasons.
*   **Document Fields:**
    *   `id`: (Document ID, auto-generated by Firestore)
    *   `name`: String (e.g., "2025-2026 Season")
    *   `isActive`: Boolean (true if this is the currently selected season, false otherwise)
    *   `createdAt`: Timestamp (date and time of creation)

**10.2. `dancers` Collection**
*   Stores profiles for all dancers.
*   **Document Fields:**
    *   `id`: (Document ID, auto-generated by Firestore)
    *   `name`: String (Dancer's full name)
    *   `dateOfBirth`: Timestamp (Dancer's full date of birth for accurate age calculation)
    *   `schoolGrade`: String (e.g., "Kindergarten", "1st Grade", "Senior")
    *   `studioId`: String (Reference to the studio's configuration, implicitly linked to the user's data)

**10.3. `choreographers` Collection**
*   Stores profiles for choreographers.
*   **Document Fields:**
    *   `id`: (Document ID, auto-generated by Firestore)
    *   `name`: String (Choreographer's full name)
    *   `studioId`: String (Reference to the studio's configuration)

**10.4. `dances` Collection**
*   Contains details for each choreographed dance.
*   **Document Fields:**
    *   `id`: (Document ID, auto-generated by Firestore)
    *   `seasonId`: String (Reference to the `seasons` document this dance belongs to)
    *   `title`: String (Name of the dance, e.g., "Senior Contemporary 2")
    *   `choreographerId`: String (Reference to the `choreographers` document assigned to this dance)
    *   `style`: String (e.g., "Ballet", "Tap", "Jazz", "Hip Hop", "Contemporary", "Lyrical")
    *   `songTitle`: String (Title of the song used for the dance)
    *   `songLength`: String (e.g., "2:30", "3:15")
    *   `dancerIds`: Array of Strings (List of `dancers` document IDs assigned to this dance)
    *   `createdAt`: Timestamp
    *   `updatedAt`: Timestamp

**10.5. `studio_config` Collection**
*   Stores global configuration settings for the studio. This will likely be a single document per user/studio.
*   **Document Fields:**
    *   `id`: (Document ID, e.g., "default" or user-specific ID)
    *   `smallGroupMin`: Number (Minimum dancers for a "Small Group")
    *   `smallGroupMax`: Number (Maximum dancers for a "Small Group")
    *   `largeGroupMin`: Number (Minimum dancers for a "Large Group")
    *   `largeGroupMax`: Number (Maximum dancers for a "Large Group")
    *   `lineMin`: Number (Minimum dancers for a "Line")
    *   `lineMax`: Number (Maximum dancers for a "Line")
    *   `studioName`: String (Optional: Name of the studio)
    *   `studioId`: String (Implicitly linked to the user's data)