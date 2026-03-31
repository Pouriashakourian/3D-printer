# 3D Print Management System - Developer Documentation

## Overview

The 3D Print Management System is a comprehensive web application built with Django that enables users to upload 3D model files, slice them into G-code, and manage print jobs on connected 3D printers. The system integrates with OctoPrint for printer control and uses PrusaSlicer for STL to G-code conversion.

### Key Features

- **User Authentication**: Registration, login, and admin setup
- **File Management**: Upload, view, and delete 3D model files (primarily STL)
- **Slicing Service**: Asynchronous conversion of STL files to G-code using PrusaSlicer
- **Printer Management**: Integration with OctoPrint-enabled 3D printers
- **Print Job Tracking**: Monitor print progress and job status
- **Admin Panel**: System administration and user management

### Technology Stack

- **Backend**: Python 3.x, Django 5.2
- **Database**: SQLite (development), PostgreSQL (production via Docker)
- **Frontend**: HTML, CSS, JavaScript, Bootstrap
- **Asynchronous Tasks**: Celery with Redis
- **External Services**:
  - OctoPrint API for printer control
  - PrusaSlicer for G-code generation
  - SlicerAPI (FastAPI service) for slicing operations
- **Containerization**: Docker, Docker Compose

## Architecture

### System Components

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Web Browser   │    │   Django App    │    │   External APIs │
│                 │    │                 │    │                 │
│ - User Interface│◄──►│ - User_Dashboard│◄──►│ - OctoPrint     │
│ - File Upload   │    │ - Printer_Controller│    │ - SlicerAPI     │
│ - Dashboard     │    │ - Slicer        │    │                 │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                              │                        │
                              ▼                        ▼
                       ┌─────────────────┐    ┌─────────────────┐
                       │   Database      │    │   File Storage  │
                       │   (SQLite/PG)   │    │   (Local/Docker)│
                       └─────────────────┘    └─────────────────┘
                              ▲
                              │
                       ┌─────────────────┐
                       │   Celery Worker │
                       │   (Async Tasks) │
                       └─────────────────┘
```

### Django Apps Structure

- **Root_Project**: Main settings, URLs, and configuration
- **User_Dashboard**: User authentication, file management, main dashboard
- **Printer_Controller**: Printer management and print job handling
- **Slicer**: Slicing job management and SlicerAPI integration

### External Services

- **SlicerAPI**: FastAPI service that wraps PrusaSlicer for G-code generation
- **Redis**: Message broker for Celery tasks
- **PostgreSQL**: Production database (Docker service)

## Models

### PrintFile (User_Dashboard)

Represents uploaded 3D model files.

| Field | Type | Description |
|-------|------|-------------|
| id | BigAutoField | Primary key |
| user | ForeignKey(User) | File owner |
| title | CharField | File title |
| file | FileField | Uploaded file (stored in media/3d_models/) |
| uploaded_at | DateTimeField | Upload timestamp |
| status | CharField | 'Pending', 'Approved', 'Blocked' |
| file_type | CharField | File type (e.g., 'stl') |

**Relationships**:
- Belongs to User
- Has many PrintJob
- Has many SlicingJob

### Printer (Printer_Controller)

Represents 3D printers integrated via OctoPrint.

| Field | Type | Description |
|-------|------|-------------|
| id | BigAutoField | Primary key |
| name | CharField | Printer name |
| api_url | CharField | OctoPrint API URL |
| api_key | CharField | OctoPrint API key |
| port | IntegerField | API port |
| user | ForeignKey(User, null=True) | Owner (optional) |
| is_active | BooleanField | Active status |
| date_added | DateTimeField | Registration date |
| last_connection | DateTimeField | Last API connection |
| printer_model | CharField | Printer model |
| build_volume_x/y/z | FloatField | Build volume dimensions |
| nozzle_diameter | FloatField | Nozzle size |
| min/max_layer_height | FloatField | Layer height range |
| supported_materials | CharField | Supported materials |
| specifications | TextField | Additional specs |
| status | CharField | Current status |
| location | CharField | Physical location |
| max_concurrent_jobs | IntegerField | Max concurrent jobs |
| last_maintenance | DateTimeField | Last maintenance |
| is_featured | BooleanField | Featured printer |

**Relationships**:
- Belongs to User (optional)
- Has many PrintJob

### PrintJob (Printer_Controller)

Tracks print job execution.

| Field | Type | Description |
|-------|------|-------------|
| id | BigAutoField | Primary key |
| printer | ForeignKey(Printer) | Target printer |
| print_file | ForeignKey(PrintFile) | File to print |
| user | ForeignKey(User) | Job owner |
| status | CharField | 'queued', 'printing', 'completed', 'failed', 'cancelled' |
| start_time | DateTimeField | Job start time |
| end_time | DateTimeField | Job completion time |
| estimated_time | FloatField | Estimated print time (hours) |
| progress | FloatField | Print progress (0-100%) |
| color | CharField | Filament color |
| estimated_material | FloatField | Estimated material usage (grams) |
| price | DecimalField | Job cost |
| notes | TextField | Additional notes |

**Relationships**:
- Belongs to Printer, PrintFile, User

### SlicingJob (Slicer)

Manages STL to G-code conversion jobs.

| Field | Type | Description |
|-------|------|-------------|
| id | BigAutoField | Primary key |
| user | ForeignKey(User) | Job owner |
| name | CharField | Job name |
| print_file | ForeignKey(PrintFile) | Source STL file |
| created_at | DateTimeField | Job creation time |
| started_at | DateTimeField | Job start time |
| completed_at | DateTimeField | Job completion time |
| error_message | TextField | Error details if failed |
| gcode_file | FileField | Generated G-code file |
| estimated_print_time | FloatField | Estimated print time |
| estimated_filament_usage | FloatField | Estimated filament usage |
| status | CharField | 'processing', 'completed', 'failed' |

**Relationships**:
- Belongs to User, PrintFile

## APIs

### Django REST Endpoints

#### User Dashboard
- `GET/POST /` - Landing page
- `GET/POST /admin-setup/` - Initial admin setup
- `GET/POST /user/signin/` - User login
- `GET/POST /user/signup/` - User registration
- `GET /user/dashboard/` - Main dashboard
- `GET/POST /dashboard/upload/` - File upload
- `POST /dashboard/delete/<int:pk>/` - Delete file
- `GET /printers/` - Available printers
- `POST /print/start/<int:file_id>/` - Start print job

#### Printer Controller
- `GET /printer/` - Printer dashboard
- `GET/POST /printer/printers/add/` - Add printer (admin)
- `GET/POST /printer/printers/<int:printer_id>/edit/` - Edit printer (admin)
- `GET /printer/printers/<int:printer_id>/` - View printer details
- `GET /printer/print/job/<int:job_id>/progress/` - Get print progress

#### Slicer
- `POST /slicer/slice/<int:file_id>/` - Start slicing job
- `GET /slicer/slice/status/<task_id>/` - Check slicing status

### SlicerAPI (FastAPI)

#### Endpoints
- `GET /health` - Health check
- `POST /slice` - Slice STL to G-code
- `GET /` - API information

#### Slice Request
```json
{
  "stl_file_path": "/app/3d_models/file.stl",
  "config_file_path": "/app/config/prusa_mk3_standard_bundle.ini",
  "output_filename": "file.gcode"
}
```

#### Slice Response
```json
{
  "success": true,
  "message": "Slicing completed successfully",
  "gcode_path": "/app/gcode_files/file.gcode"
}
```

## Workflows

### File Upload Flow
1. User uploads STL file via dashboard
2. File validated and stored in media/3d_models/
3. PrintFile record created with status 'Approved' or 'Blocked'
4. User can view/manage uploaded files

### Slicing Flow
1. User initiates slicing for approved STL file
2. Celery task created for asynchronous processing
3. SlicingJob record created
4. SlicerAPI called with file paths
5. PrusaSlicer converts STL to G-code
6. G-code stored in media/Gcode_File/
7. SlicingJob updated with completion status
8. User notified of completion

### Print Job Flow
1. User selects printer and starts print job
2. PrintJob record created with status 'queued'
3. Printer status checked via OctoPrint API
4. If operational, G-code uploaded and printing started
5. PrintJob status updated to 'printing'
6. Progress monitored via API calls
7. Job completed when printing finishes

## Setup and Installation

### Prerequisites
- Docker and Docker Compose
- Git

### Local Development Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd 3d-print-management
```

2. Create environment file:
```bash
cp .env.example .env
# Edit .env with your settings
```

3. Start services:
```bash
docker-compose up -d
```

4. Run migrations:
```bash
docker-compose exec web python manage.py migrate
```

5. Create admin user:
```bash
docker-compose exec web python manage.py createsuperuser
```

6. Access the application:
- Web app: http://localhost:8000
- Admin panel: http://localhost:8000/admin/

### Production Deployment

1. Set environment variables for production
2. Use PostgreSQL instead of SQLite
3. Configure proper ALLOWED_HOSTS and SECRET_KEY
4. Set up SSL certificates
5. Configure reverse proxy (nginx)

### Configuration

#### Environment Variables
- `DEBUG`: Enable/disable debug mode
- `SECRET_KEY`: Django secret key
- `ALLOWED_HOSTS`: Comma-separated host list
- `SLICER_API_URL`: SlicerAPI service URL
- `REDIS_HOST`: Redis service host
- `OCTOPRINT_API_KEY`: Default OctoPrint API key
- `OCTOPRINT_HOST`: Default OctoPrint host

#### File Structure
```
3d-print-management/
├── 3D_Manager/          # Django project
│   ├── Root_Project/    # Settings and main URLs
│   ├── User_Dashboard/  # User management app
│   ├── Printer_Controller/  # Printer control app
│   ├── Slicer/          # Slicing app
│   └── media/           # User uploads
├── SlicerAPI/           # FastAPI slicing service
├── docker-compose.yaml  # Service orchestration
├── Dockerfile           # Web service container
└── requirements.txt     # Python dependencies
```

## Development Guidelines

### Code Style
- Follow PEP 8 Python style guide
- Use Django best practices
- Write comprehensive docstrings
- Use type hints where appropriate

### Testing
- Write unit tests for models and services
- Use Django's test framework
- Test API endpoints
- Mock external API calls

### Security
- Validate all user inputs
- Use Django's authentication system
- Implement proper permission checks
- Sanitize file uploads
- Use HTTPS in production

### Contributing
1. Create feature branch from main
2. Write tests for new functionality
3. Ensure all tests pass
4. Submit pull request with description

## Troubleshooting

### Common Issues

#### Slicing Fails
- Check SlicerAPI service is running
- Verify PrusaSlicer is installed in container
- Check file paths and permissions
- Review SlicerAPI logs

#### Printer Connection Issues
- Verify OctoPrint API credentials
- Check network connectivity
- Ensure printer is powered on
- Review OctoPrint logs

#### File Upload Problems
- Check file size limits
- Verify supported file types
- Check disk space
- Review Django media settings

### Logs
- Django logs: `docker-compose logs web`
- Celery logs: `docker-compose logs celery`
- SlicerAPI logs: `docker-compose logs slicer`
- Redis logs: `docker-compose logs redis`

## API Reference

### Django Views

#### Authentication
- `signin_view()`: Handle user login
- `signup_view()`: Handle user registration
- `logout_view()`: Handle user logout

#### File Management
- `dashboard_upload_file()`: Handle file uploads
- `delete_file()`: Delete user files
- `file_detail()`: Display file information

#### Printer Management
- `printer_list()`: List available printers
- `printer_detail()`: Display printer information
- `start_print()`: Initiate print job

#### Admin
- `admin_panel()`: Admin dashboard
- `user_management()`: User administration
- `printer_management()`: Printer administration

### Services

#### PrinterService
- `check_printer_status()`: Check printer online status
- `send_gcode_to_printer()`: Send G-code to printer
- `get_print_progress()`: Get print job progress

#### Slicer Services
- `slice_file()`: Initiate slicing job
- `calculate_print_estimates()`: Estimate print parameters
- `get_available_filament_colors()`: Get color options

### Tasks
- `slice_file_task()`: Asynchronous slicing task

## Future Enhancements

- Real-time WebSocket notifications
- Multiple printer support per job
- Advanced slicing parameters
- Print queue management
- Cost calculation and billing
- User permissions and roles
- API rate limiting
- Monitoring and analytics
- Mobile app companion


## Sequence Diagram 
- [Sequence Diagrams](docs/sequence-diagrams.md) (PlantUML diagrams for upload, slicing, and printing flows)