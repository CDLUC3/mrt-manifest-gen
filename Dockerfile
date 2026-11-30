#*********************************************************************
#   Copyright 2019 Regents of the University of California
#   All rights reserved
#*********************************************************************
# See https://itnext.io/docker-rails-puma-nginx-postgres-999cd8866b18

FROM public.ecr.aws/lambda/ruby:3.4
ARG BUILD_TAG

RUN dnf clean all && \
    dnf -y update && \
    dnf -y upgrade && \
    dnf -y install gcc make git && \
    dnf clean all

ENV RACK_CONFIG=app/config_mrt.ru
ENV TZ=America/Los_Angeles

RUN mkdir -p /tmp/inventory && chmod -R 777 /tmp/inventory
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

RUN dnf -y remove \
      gcc make git gcc-plugin-annobin annobin-plugin-gcc perl-Git glibc-devel libxcrypt-devel kernel6.18-headers && \
    dnf clean all


# This structure assumes the following:
#   lambda_function.rb contains a module name LambdaFunctions which contains a class Handler
# That class conforms to the method signature expected for a Lambda.
CMD [ "lambda_function.LambdaFunctions::Handler.process" ]
