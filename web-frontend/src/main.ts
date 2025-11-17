import { bootstrapApplication } from '@angular/platform-browser';
import { App } from './app/app';
import { provideRouter } from '@angular/router';
import { provideHttpClient, withInterceptors } from '@angular/common/http';
import { routes } from './app/app.routes';
import { JwtInterceptor } from './app/interceptors/jwt-interceptor';
import { provideMarkdown } from 'ngx-markdown';

bootstrapApplication(App, {
  providers: [
    provideRouter(routes),

    provideHttpClient(withInterceptors([JwtInterceptor])),

    provideMarkdown(),
  ],
}).catch((err) => console.error(err));
