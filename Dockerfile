FROM ruby:3.2.6

RUN apt-get update -y && apt-get install -y \
  build-essential \
  libpq-dev \
  nodejs \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile Gemfile.lock ./
RUN gem install bundler && bundle install

COPY . .

CMD ["bash", "-lc", "bundle exec rails s -b 0.0.0.0 -p 3000"]
