#*********************************************************************
#   Copyright 2019 Regents of the University of California
#   All rights reserved
#*********************************************************************
# See https://itnext.io/docker-rails-puma-nginx-postgres-999cd8866b18

FROM public.ecr.aws/lambda/ruby:3.4 as build

RUN dnf clean all && \
    dnf -y update && \
    dnf -y upgrade && \
    dnf -y install gcc make git && \
    dnf clean all

WORKDIR /var/task
# Add Admin Tool Code to the image
COPY Gemfile* /var/task/

# Bundle dependencies
RUN bundle install

COPY app /var/task/app
COPY inventory /var/task/inventory
COPY lambda_function.rb /var/task
COPY .bundle/config /var/task/.bundle/config
RUN bundle install

FROM public.ecr.aws/lambda/ruby:3.4

RUN dnf clean all && \
    dnf -y update && \
    dnf -y upgrade && \
    dnf clean all

ENV RACK_CONFIG=app/config_mrt.ru
ENV TZ=America/Los_Angeles

COPY --from=build /var/task /var/task

RUN mkdir -p /tmp/inventory && chmod -R 777 /tmp/inventory

# This structure assumes the following:
#   lambda_function.rb contains a module name LambdaFunctions which contains a class Handler
# That class conforms to the method signature expected for a Lambda.
CMD [ "lambda_function.LambdaFunctions::Handler.process" ]
