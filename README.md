# 3D Print Management

A web application built with Django for managing 3D print files. This project allows users to register, log in, upload STL files, view their uploaded files, and manage them. It includes a basic structure for potential future integration with 3D printer controllers (like OctoPrint) and slicing software. The application is containerized using Docker and Docker Compose for easier setup and deployment.

## Features

*   **User Authentication:** User registration and login functionality.
*   **Dashboard:** A central dashboard for logged-in users.
*   **File Upload:** Users can upload 3D model files.
    *   Currently supports `.stl` files.
*   **File Management:** View a list of uploaded files with status, size, and upload date.
*   **File Deletion:** Users can delete their uploaded files.
*   **Static Pages:** Includes Landing Page, Terms & Conditions, Privacy Policy, and a custom 404 page.
*   **Dockerized:** Uses Docker and Docker Compose for containerization with a PostgreSQL database service.
*   **(Stubbed) Printer Control:** Basic structure for printer control features ([`Printer_Controller`](/Users/miladherfeh/Projects/DIGITECH%20/3D%20Print%20Managment%20SS25/3d-print-management/3D_Manager/Printer_Controller/)).
*   **(Stubbed) Slicer:** Basic structure for slicing features ([`Slicer`](/Users/miladherfeh/Projects/DIGITECH%20/3D%20Print%20Managment%20SS25/3d-print-management/3D_Manager/Slicer/)).

## Technology Stack

*   **Backend:** Python, Django
*   **Database:** PostgreSQL (managed via Docker Compose), SQLite (default for local non-Docker dev)
*   **Frontend:** HTML, CSS, JavaScript, Bootstrap
*   **Containerization:** Docker, Docker Compose
*   **Dependencies:** `requests`

## Project Structure

```
.
├── 3D_Manager/             # Django project root
│   ├── manage.py
│   ├── Root_Project/       # Django project settings and main urls
│   ├── User_Dashboard/     # Django app for user authentication, dashboard, file management
│   ├── Printer_Controller/ # Django app (stub) for printer interaction
│   ├── Slicer/             # Django app (stub) for slicing
│   └── media/              # User uploaded files (created at runtime)
├── DockerFile              # Docker configuration for the Django web service
├── docker-compose.yaml     # Docker Compose configuration for services (web, db)
├── requirements.txt        # Python dependencies
└── README.md               # This file
```

## Setup and Installation (using Docker)

1.  **Prerequisites:**
    *   Docker: [Install Docker](https://docs.docker.com/get-docker/)
    *   Docker Compose: Usually included with Docker Desktop. [Install Docker Compose](https://docs.docker.com/compose/install/) if needed.

2.  **Clone the Repository:**
    ```bash
    git clone <your-repository-url>
    cd 3d-print-management
    ```

3.  **Create External Docker Network (if not exists):**
    The `docker-compose.yaml` uses an external network `digitech_network`. Create it if it doesn't exist:
    ```bash
    docker network create digitech_network
    ```

4.  **Build and Run Containers:**
    ```bash
    docker-compose up --build -d
    ```
    *   `--build`: Forces Docker to build the images.
    *   `-d`: Runs the containers in detached mode (in the background).

5.  **Apply Database Migrations:**
    Once the containers are running, apply the Django database migrations:
    ```bash
    docker-compose exec web python manage.py migrate
    ```

6.  **Create Superuser (Optional):**
    To access the Django admin interface:
    ```bash
    docker-compose exec web python manage.py createsuperuser
    ```
    Follow the prompts to create an admin user.

7.  **Access the Application:**
    Open your web browser and navigate to: `http://localhost:8000`
    *   Admin Interface: `http://localhost:8000/admin/`

## Usage

1.  Navigate to `http://localhost:8000`.
2.  Click "Get Started" to go to the Sign In page.
3.  If you don't have an account, click "Sign up" and register.
4.  Log in with your credentials.
5.  You will be redirected to the main dashboard.
6.  Use the sidebar to navigate:
    *   **Dashboard:** Overview page.
    *   **Upload Files:** Upload `.stl` files and view/delete existing uploads.

## Stopping the Application

```bash
docker-compose down
```
To remove the database volume as well (Warning: This deletes all database data):
```bash
docker-compose down -v
```
