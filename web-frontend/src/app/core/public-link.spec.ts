import { TestBed } from '@angular/core/testing';
import { HttpClientTestingModule } from '@angular/common/http/testing';
import { PublicLink } from './public-link';

describe('PublicLink', () => {
  let service: PublicLink;

  beforeEach(() => {
    TestBed.configureTestingModule({
      imports: [HttpClientTestingModule],
      providers: [PublicLink]
    });
    service = TestBed.inject(PublicLink);
  });

  it('should be created', () => {
    expect(service).toBeTruthy();
  });
});
